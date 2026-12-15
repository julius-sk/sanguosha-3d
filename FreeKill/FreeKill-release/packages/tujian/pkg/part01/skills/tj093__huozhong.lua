-- General: tj093__weifeng (魏讽)  Skill: tj093__huozhong (惑众)
-- adapted from tenyear/pkg/tenyear_huicui/skills/huozhong.lua (GPL-3.0)
local huozhong = fk.CreateSkill {
  name = "tj093__huozhong",
}

Fk:loadTranslationTable {
  ["tj093__huozhong"] = "惑众",
  [":tj093__huozhong"] = "出牌阶段限两次，你可以展示一张牌并选择攻击范围内任意名其他角色，这些角色依次选择一项：1.获得另一名其他角色一张牌；2.交给你一张牌。均选择后，手牌数最多的其他角色展示手牌并将所有与你展示牌类型相同的牌置于牌堆顶。",

  ["#tj093__huozhong"] = "惑众：选择一张牌展示",
  ["#tj093__huozhong-choose"] = "惑众：选择攻击范围内任意名角色",
  ["#tj093__huozhong-select"] = "惑众：选择获得另一名角色一张牌或交给 %src 一张牌",
  ["tj093__huozhong_give"] = "给出牌",
  ["tj093__huozhong_prey"] = "获得牌",

}

huozhong:addAuxActiveSkill("tj093__huozhong_active", {
  interaction = function(self, player)
    local choices = { "tj093__huozhong_prey", "tj093__huozhong_give" }
    if player:isNude() then
      table.removeOne(choices, "tj093__huozhong_give")
    end
    local huozhongUser = player:getMark("tj093__huozhong-temp")
    if not table.find(Fk:currentRoom().alive_players, function(p)
        return not p:isNude() and p ~= player and p.id ~= huozhongUser
      end) then
      table.removeOne(choices, "tj093__huozhong_prey")
    end
    if #choices == 0 then
      choices = { "tj093__huozhong_give" }
    end
    return UI.OptionBox { options = choices }
  end,
  min_card_num = 0,
  max_card_num = 1,
  min_target_num = 0,
  max_target_num = 1,
  card_filter = function(self, player, to_select, selected)
    if self.interaction.data == "tj093__huozhong_give" then
      return #selected == 0
    end
    return false
  end,
  target_filter = function(self, player, to_select, selected, selected_cards, card, extra_data)
    if self.interaction.data == "tj093__huozhong_prey"  then
      return #selected == 0 and not to_select:isNude() and player ~= to_select and to_select.id ~= extra_data.huozhongUser
    else
      return false
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    return #selected + #selected_cards == 1
  end,
})

huozhong:addEffect("active", {
  anim_type = "control",
  prompt = "#tj093__huozhong",
  card_num = 1,
  target_num = 0,
  max_phase_use_time = 2,
  times = function(self, player)
    return player.phase == Player.Play and 2 - player:usedEffectTimes(huozhong.name, Player.HistoryPhase) or -1
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local c_type = Fk:getCardById(effect.cards[1]).type
    player:showCards(effect.cards)
    if player.dead then return end
    local targets = table.filter(room.alive_players, function(p)
      return player:inMyAttackRange(p)
    end)
    if #targets == 0 then return end
    targets = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = #targets,
      prompt = "#tj093__huozhong-choose",
      skill_name = huozhong.name,
      cancelable = true,
    })
    if #targets == 0 then return end
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if p.dead then
        goto continue
      end
      local cards, tos = {}, {}
      if not p:isNude() then
        cards = { p:getCardIds("he")[1] }
      else
        tos = { table.find(room.alive_players, function(to) return to ~= p and to ~= player and not to:isNude() end) }
      end
      if #cards == 0 and #tos == 0 then
        goto continue
      end
      room:setPlayerMark(p, "tj093__huozhong-temp", player.id)
      local success, dat = room:askToUseActiveSkill(p, {
        skill_name = "tj093__huozhong_active",
        prompt = "#tj093__huozhong-select:" .. player.id,
        cancelable = false,
        extra_data = { huozhongUser = player.id }
      })
      room:setPlayerMark(p, "tj093__huozhong-temp", 0)
      if success and dat then
        cards = dat.cards
        tos = dat.targets
      end
      if #cards > 0 then
        room:moveCardTo(cards, Player.Hand, player, fk.ReasonGive, huozhong.name, nil, false, p)
      elseif #tos > 0 then
        local to = tos[1]
        local card = room:askToChooseCard(p, {
          target = to,
          flag = "he",
          skill_name = huozhong.name,
        })
        room:obtainCard(p, card, false, fk.ReasonPrey, p, huozhong.name)
      end
      ::continue::
    end
    targets = {}
    local max_hc = 1
    for _, p in ipairs(room:getAlivePlayers()) do
      if p ~= player then
        local x = p:getHandcardNum()
        if x > max_hc then
          max_hc = x
          targets = { p }
        elseif x == max_hc then
          table.insert(targets, p)
        end
      end
    end
    for _, p in ipairs(targets) do
      if not (p.dead or p:isKongcheng()) then
        local cards = table.filter(p:getCardIds("h"), function(id)
          return Fk:getCardById(id).type == c_type
        end)
        p:showCards(p:getCardIds("h"))
        cards = table.filter(p:getCardIds("h"), function(id)
          return table.contains(cards, id)
        end)
        if #cards > 0 then
          room:moveCardTo(table.reverse(cards), Card.DrawPile, nil, fk.ReasonPut, huozhong.name, nil, true, p)
        end
      end
    end
  end,
})

-- AI：只在攻击范围内有队友、且有敌人有牌时发动（队友会去拿敌人的牌）；展示最不值钱的一张（优先基本牌）。
-- 选人只选攻击范围内的队友。被选的角色：能拿就拿自己敌人里牌最多的那个，否则交出最不值钱的牌。
local function huozhongEnemyWithCards(ai, exclude)
  local best
  for _, p in ipairs(ai.room.alive_players) do
    if p ~= ai.player and p.id ~= exclude and ai:isEnemy(p) and not p:isNude() and
      (not best or #p:getCardIds("he") > #best:getCardIds("he")) then
      best = p
    end
  end
  return best
end
huozhong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "tj093__huozhong_active" then
      local user = (ai.data[4] or {}).huozhongUser
      local choices = Fk.skills["tj093__huozhong_active"]:interaction(ai.player).choices or {}
      if table.contains(choices, "tj093__huozhong_prey") then
        ai.handler:update("Interaction", "1", "update", "tj093__huozhong_prey")
        local best
        for _, p in ipairs(ai:getEnabledTargets()) do
          if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
        end
        if best then return { {}, { best }, "tj093__huozhong_prey" }, 1 end
      end
      if table.contains(choices, "tj093__huozhong_give") then
        ai.handler:update("Interaction", "1", "update", "tj093__huozhong_give")
        local cards = ai:getEnabledCards()
        if #cards > 0 then
          ai:sortCards(cards, "keep_value")
          return { { cards[1] }, {}, "tj093__huozhong_give" }, 1
        end
      end
      if table.contains(choices, "tj093__huozhong_prey") then
        ai.handler:update("Interaction", "1", "update", "tj093__huozhong_prey")
        local t = ai:getEnabledTargets()[1]
        if t then return { {}, { t }, "tj093__huozhong_prey" }, 1 end
      end
      return nil
    elseif ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if not huozhongEnemyWithCards(ai, ai.player.id) then return nil end
    if not table.find(ai.room.alive_players, function(p)
      return p ~= ai.player and ai:isFriend(p) and ai.player:inMyAttackRange(p)
    end) then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local pick = table.find(cards, function(id) return Fk:getCardById(id).type == Card.TypeBasic end) or cards[1]
    return { { pick }, {} }, 30
  end,
})
huozhong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local ret = table.filter(ai:getEnabledTargets(), function(p) return p ~= ai.player and ai:isFriend(p) end)
    return ret, #ret
  end,
})

return huozhong
