local lance = fk.CreateSkill {
  name = "mini__lance",
}

Fk:loadTranslationTable{
  ["mini__lance"] = "览策",
  [":mini__lance"] = "出牌阶段限一次，你可以将至多两张牌置为“帷谟”牌，然后你可以视为使用一张普通锦囊牌（目标数不能大于放置牌的目标数之和）。",

  ["#mini__lance"] = "览策：将至多两张牌置为“帷谟”牌，然后可以视为使用一张普通锦囊牌",
  ["#mini__lance-use"] = "览策：你可以视为使用一张牌",

  ["$mini__lance1"] = "当世智策众多，然称奇者少矣。",
  ["$mini__lance2"] = "遍览世之奇策，多取之于吾，未有同者矣。",
}

---@param card Card
local function getTargetNum(player, card)
  if card.skill.target_num then
    if card.name == "collateral" then
      return 1
    else
      return card.skill.target_num
    end
  elseif card.is_passive then
    return 0
  elseif card.type == Card.TypeEquip then
    return 1
  elseif card.skill.min_target_num == 0 then
    if card.multiple_targets then
      if card.skill:modTargetFilter(player, player, {}, card) then
        return #player.room.alive_players
      else
        return #player.room.alive_players - 1
      end
    else
      return 1
    end
  else
    return card.skill.max_target_num
  end
end

lance:addEffect("active", {
  anim_type = "special",
  prompt = "#mini__lance",
  min_card_num = 1,
  max_card_num = 2,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(lance.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 2
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local orig_cards = table.map(effect.cards, function(c) return Fk:cloneCard(Fk:getCardById(c).name) end)
    player:addToPile("$mini__weimo", effect.cards, false, lance.name, player)
    if player.dead then return end
    local names = table.filter(Fk:getAllCardNames("t"), function (name)
      return getTargetNum(player, Fk:cloneCard(name)) > 0 and
        getTargetNum(player, Fk:cloneCard(name)) <= getTargetNum(player, orig_cards[1]) + (orig_cards[2] and getTargetNum(player, orig_cards[2]) or 0)
    end)
    if #names > 0 then
      room:askToUseVirtualCard(player, {
        name = names,
        skill_name = lance.name,
        prompt = "#mini__lance-use",
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
    end
  end,
})

return lance
