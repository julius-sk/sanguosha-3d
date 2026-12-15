-- General: 郤正 (tj172__xizheng)
-- Skill: 文灿 (tj172__wencan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/wencan.lua (GPL-3.0)
local tj172__wencan = fk.CreateSkill {
  name = "tj172__wencan",
}

Fk:loadTranslationTable{
  ["tj172__wencan"] = "文灿",
  [":tj172__wencan"] = "出牌阶段限一次，你可以令至多两名体力值不同的其他角色依次选择一项：1.弃置两张花色不同的牌；2.令你本回合对其使用牌无距离与次数限制。",

  ["#tj172__wencan"] = "文灿：选择至多两名体力值不同的角色，其选择弃牌或你对其使用牌无距离次数限制",
  ["tj172__wencan_active"] = "文灿",
  ["#tj172__wencan-discard"] = "文灿：弃置两张不同花色的牌，否则 %src 本回合对你使用牌无限制",
  ["@@tj172__wencan-turn"] = "文灿",
}

tj172__wencan:addAuxActiveSkill("tj172__wencan_active", {
  mute = true,
  card_num = 2,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    local card = Fk:getCardById(to_select)
    if not player:prohibitDiscard(card) and card.suit ~= Card.NoSuit then
      if #selected == 0 then
        return true
      elseif #selected == 1 then
        return card.suit ~= Fk:getCardById(selected[1]).suit
      else
        return false
      end
    end
  end,
})

tj172__wencan:addEffect("active", {
  anim_type = "control",
  prompt = "#tj172__wencan",
  card_num = 0,
  min_target_num = 1,
  max_target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(tj172__wencan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected < 2 and to_select ~= player then
      if #selected == 0 then
        return true
      elseif #selected == 1 then
        return to_select.hp ~= selected[1].hp
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:sortByAction(effect.tos)
    for _, p in ipairs(effect.tos) do
      if not p.dead then
        local success, dat = room:askToUseActiveSkill(p, {
          skill_name = "tj172__wencan_active",
          prompt = "#tj172__wencan-discard:"..player.id,
          cancelable = true,
          skip = true,
        })
        if success and dat then
          room:throwCard(dat.cards, tj172__wencan.name, p, p)
        else
          room:setPlayerMark(p, "@@tj172__wencan-turn", 1)
          room:addTableMark(player, "tj172__wencan-turn", p.id)
        end
      end
    end
  end,
})

tj172__wencan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return player == target and
      table.find(data.tos, function (p)
        return table.contains(player:getTableMark("tj172__wencan-turn"), p.id)
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

tj172__wencan:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("tj172__wencan-turn"), to.id)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark("tj172__wencan-turn"), to.id)
  end,
})

-- AI：出牌阶段对至多两名体力值不同的敌人发动（先于出杀）；
--     被文灿选中时：发动者是敌人且自己手牌够多（≥3）才弃两张最不值钱的牌，否则让其无限制
tj172__wencan:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 7,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" then
      if ai.data[1] ~= "tj172__wencan_active" then
        local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
        if aux and aux ~= self then return aux:think(ai) end
        return nil
      end
      local from = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[2]))
      if not from or ai:isFriend(from) or ai.player:getHandcardNum() < 3 then return nil end
      local cards = ai:getEnabledCards()
      ai:sortCards(cards, "keep_value")
      if #cards == 0 then return nil end
      local c1 = cards[1]
      ai:selectCard(c1, true)
      local rest = ai:getEnabledCards()
      ai:selectCard(c1, false)
      ai:sortCards(rest, "keep_value")
      local c2 = table.find(rest, function(id) return id ~= c1 end)
      if not c2 then return nil end
      return { { c1, c2 }, {} }, 1
    end
    local enemies = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    if #enemies == 0 then return end
    table.sort(enemies, function(a, b) return a.hp < b.hp end)
    local tos = { enemies[1] }
    local second = table.find(enemies, function(p) return p.hp ~= enemies[1].hp end)
    if second then table.insert(tos, second) end
    return { {}, tos }, 40 * #tos
  end,
})

return tj172__wencan
