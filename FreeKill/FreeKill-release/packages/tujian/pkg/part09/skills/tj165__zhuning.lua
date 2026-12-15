-- General: 刘永 (tj165__liuyong) / Skill: 诛佞
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhuning.lua
local zhuning = fk.CreateSkill {
  name = "tj165__zhuning",
}

Fk:loadTranslationTable{
  ["tj165__zhuning"] = "诛佞",
  [":tj165__zhuning"] = "出牌阶段限一次，你可以将至少一张牌交给一名其他角色，这些牌标记为“隙”，然后你可以视为使用一张无次数距离限制的任意副类别【杀】或伤害类锦囊牌，若此牌未造成伤害，此阶段“诛佞”改为出牌阶段限两次。",

  ["#tj165__zhuning"] = "诛佞：交给一名角色任意张牌（标记为“隙”），然后视为使用一张伤害牌",
  ["@@tj165__zhuning-inhand"] = "隙",
  ["#tj165__zhuning-use"] = "诛佞：你可以视为使用一张不计次数的伤害牌",

}

zhuning:addEffect("active", {
  anim_type = "support",
  prompt = "#tj165__zhuning",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhuning.name, Player.HistoryPhase) < 1 + player:getMark("tj165__zhuning-phase")
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, zhuning.name, nil, false, player, "@@tj165__zhuning-inhand")
    if player.dead then return end
    local names = table.filter(Fk:getAllCardNames("bt"), function(name)
      local card = Fk.all_card_types[name]
      return card.trueName == "slash" or (card.type == Card.TypeTrick and card.is_damage_card)
    end)
    local use = room:askToUseVirtualCard(player, {
      name = names,
      skill_name = zhuning.name,
      prompt = "#tj165__zhuning-use",
      extra_data = {
        bypass_times = true,
        bypass_distances = true,
        extraUse = true,
      },
    })
    if use and not player.dead and not use.damageDealt then
      room:setPlayerMark(player, "tj165__zhuning-phase", 1)
    end
  end,
})

-- AI helper: best virtual damage card among names -> { name, targets }, benefit
local function bestDamageUse(ai, names, extra)
  local best, best_v = nil, 0
  for _, name in ipairs(names) do
    local card = Fk:cloneCard(name)
    card.skillName = zhuning.name
    local tos = card:getAvailableTargets(ai.player, extra)
    if #tos > 0 then
      local n = card.skill:getMinTargetNum(ai.player)
      local cands = {}
      if n == 0 then
        cands = { tos }
      elseif n == 1 then
        cands = table.map(tos, function(p) return { p } end)
      end
      for _, t in ipairs(cands) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = t, card = card }
        end)
        if v > best_v then best, best_v = { name, n == 0 and {} or t }, v end
      end
    end
  end
  return best, best_v
end

-- AI: give my least valuable card to whoever it helps most (friends first), then use the best damage card
zhuning:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] == "virtual_viewas" then
        local extra = ai.data[4]
        local plan, v = bestDamageUse(ai, extra.choices or {}, extra)
        if plan then return { {}, plan[2], plan[1] }, v end
        return nil
      end
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local to, give_v = nil, -100000
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:obtainCard(p, id, false, fk.ReasonGive, ai.player, zhuning.name)
      end)
      if v > give_v then to, give_v = p, v end
    end
    if not to then return nil end
    local names = table.filter(Fk:getAllCardNames("bt"), function(name)
      local card = Fk.all_card_types[name]
      return card.trueName == "slash" or (card.type == Card.TypeTrick and card.is_damage_card)
    end)
    local _, use_v = bestDamageUse(ai, names, { bypass_times = true, bypass_distances = true })
    local v = give_v + use_v
    if use_v <= 0 or v <= 0 then return nil end
    return { { id }, { to } }, v
  end,
})

return zhuning
