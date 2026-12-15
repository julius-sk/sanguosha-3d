-- General: 谋孙坚 (tj199__mousunjian) / Skill: 英烈 (tj199__yinglie)
-- original
local yinglie = fk.CreateSkill {
  name = "tj199__yinglie",
}

Fk:loadTranslationTable{
  ["tj199__yinglie"] = "英烈",
  [":tj199__yinglie"] = "出牌阶段限一次，你可以令一名其他角色选择一项：1.交给你一张牌，然后令你于此阶段使用【杀】的次数+1；2.令你视为对其使用一张无距离次数限制的任意【杀】。",

  ["#tj199__yinglie"] = "英烈：令一名其他角色选择：交给你一张牌且你本阶段使用【杀】次数+1；或你视为对其使用任意【杀】",
  ["#tj199__yinglie-give"] = "英烈：交给 %src 一张牌（其本阶段使用【杀】次数+1），或点“取消”令其视为对你使用一张任意【杀】",
  ["#tj199__yinglie-slash"] = "英烈：视为对 %dest 使用一张任意【杀】",
  ["@tj199__yinglie-phase"] = "英烈 杀+",
}

yinglie:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj199__yinglie",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(yinglie.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    local cards = {}
    if not to:isNude() then
      cards = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = yinglie.name,
        prompt = "#tj199__yinglie-give:"..player.id,
        cancelable = true,
      })
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, yinglie.name, nil, false, to)
      if not player.dead then
        room:addPlayerMark(player, "@tj199__yinglie-phase", 1)
      end
    else
      if player.dead or to.dead then return end
      local names = table.filter(Fk:getAllCardNames("b"), function (name)
        return Fk:cloneCard(name).trueName == "slash"
      end)
      if #names == 0 then return end
      local extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
        exclusive_targets = { to.id },
      }
      local use = room:askToUseVirtualCard(player, {
        name = names,
        skill_name = yinglie.name,
        prompt = "#tj199__yinglie-slash::"..to.id,
        cancelable = true,
        extra_data = extra_data,
        skip = true,
      })
      if use and table.contains(use.tos, to) then
        room:useCard(use)
      elseif not player.dead and not to.dead then
        -- no answer: fall back to a plain slash
        local slash = Fk:cloneCard("slash")
        slash.skillName = yinglie.name
        if player:canUseTo(slash, to, extra_data) then
          room:useVirtualCard("slash", nil, player, to, yinglie.name, true)
        end
      end
    end
  end,
})

yinglie:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return player:getMark("@tj199__yinglie-phase")
    end
  end,
})

-- AI (user): early in the phase, at the enemy a 【杀】 hurts most. The 【杀】-name box is left to the fallback
-- (no answer = plain 【杀】). Asks raised inside the skill are handed on.
yinglie:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] == "virtual_viewas" then return nil end
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local slash = Fk:cloneCard("slash")
    slash.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = slash }
        end) + 30
        if v > best_val then best, best_val = { {}, { p } }, v end
      end
    end
    return best, best_val
  end,
})
-- AI (the chosen player): a friend hands over the cheapest card; an enemy takes the 【杀】 if it holds a 【闪】 and
-- can spare the hp risk, otherwise pays the cheapest card
yinglie:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local src = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[2]) or -1)
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    if src and ai:isEnemy(src) and ai.player.hp > 1 and
      table.find(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end) then
      return {}, 0
    end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return yinglie
