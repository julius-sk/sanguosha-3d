-- General: tj278__weidongzhuo (威董卓)  Skill: 据陲
-- adapted from tenyear/pkg/tenyear_wei/skills/juchui.lua (FreeKill community package, GPL-3.0)

local tj278__juchui = fk.CreateSkill {
  name = "tj278__juchui",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj278__juchui"] = "据陲",
  [":tj278__juchui"] = "连招技（装备牌+锦囊牌），选择其中一个目标，若其体力上限小于等于你，你可令其失去或回复1点体力；若其体力上限大于你，你选择一种牌的类型，获得牌堆中一张此类别的牌且该角色本回合不能使用此类别的牌。",

  ["#tj278__juchui-choose"] = "据陲：你可以选择一名目标角色，根据双方体力上限执行效果",
  ["#tj278__juchui-max"] = "据陲：选择一种类别，你获得一张此类别牌，且令 %dest 本回合不能使用",
  ["#tj278__juchui-min"] = "据陲：选择令 %dest 执行的效果",
  ["@tj278__juchui_limit-turn"] = "据陲",
  ["@@tj278__juchui"] = "据陲 +锦囊牌",

}

tj278__juchui:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj278__juchui.name) and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[tj278__juchui.name] and  --先随便弄个记录，之后再改
      table.find(data.tos, function (p)
        return not p.dead
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data.tos, function (p)
      return not p.dead
    end)
    targets = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = tj278__juchui.name,
      prompt = "#tj278__juchui-choose",
      cancelable = true,
      no_indicate = true,
    })
    if #targets > 0 then
      local to = targets[1]
      local choice
      if to.maxHp > player.maxHp then
        choice = room:askToChoice(player, {
          choices = {"basic", "trick", "equip"},
          skill_name = tj278__juchui.name,
          prompt = "#tj278__juchui-max::" .. to.id,
        })
      else
        choice = room:askToChoice(player, {
          choices = {"recover", "loseHp"},
          skill_name = tj278__juchui.name,
          prompt = "#tj278__juchui-min::"..to.id,
        })
      end
      event:setCostData(self, {tos = {to}, choice = choice})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    if choice == "recover" then
      room:recover {
        who = to,
        num = 1,
        recoverBy = player,
        skillName = tj278__juchui.name,
      }
    elseif choice == "loseHp" then
      room:loseHp(to, 1, tj278__juchui.name)
    else
      local cards = room:getCardsFromPileByRule(".|.|.|.|.|" .. choice)
      if #cards > 0 then
        room:obtainCard(player, cards, false, fk.ReasonJustMove, player, tj278__juchui.name)
      end
      if not to.dead then
        room:addTableMarkIfNeed(to, "@tj278__juchui_limit-turn", choice.."_char")
      end
    end
  end,
})

tj278__juchui:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj278__juchui.name, true) and data.card.type == Card.TypeTrick
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local use_events = room.logic:getEventsByRule(GameEvent.UseCard, 2, function (e)
      return e.data.from == player
    end, Player.HistoryGame)
    if #use_events == 2 and use_events[2].data.card.type == Card.TypeEquip then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[tj278__juchui.name] = true
    end
  end,
})

tj278__juchui:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and table.contains(player:getTableMark("@tj278__juchui_limit-turn"), card:getTypeString().."_char")
  end,
})

-- 选人：敌人优先（失去体力 / 禁其基本牌）；没有敌人就选受伤或上限更高的友方
tj278__juchui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (p.maxHp > ai.player.maxHp or p:isWounded()) then return { p }, 1 end
    end
    return {}, 0
  end,
})
tj278__juchui:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3] or ""))
    local friend = to ~= nil and ai:isFriend(to)
    if table.contains(choices, "recover") then
      return { friend and "recover" or "loseHp" }, 1
    end
    -- 获得一张该类别的牌，并禁止目标本回合使用该类别：对敌禁基本牌，对友禁装备牌
    return { friend and "equip" or "basic" }, 1
  end,
})

-- 连招进度提示（同十周年连招技的 "@@技能名 +下一段" 标记）：上一张牌满足第一段时亮起
tj278__juchui:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj278__juchui.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj278__juchui", (data.card.type == Card.TypeEquip) and 1 or 0)
  end,
})

tj278__juchui:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@@tj278__juchui", 0)
end)

return tj278__juchui
