
local zhijian = fk.CreateSkill {
  name = "wzzz__zhijian",
}

Fk:loadTranslationTable{
  ["wzzz__zhijian"] = "直谏",
  [":wzzz__zhijian"] = "出牌阶段，你可以将一张装备牌置于其他角色的装备区里（替换原装备），然后摸一张牌。",

  ["$wzzz__zhijian1"] = "吾等受先王之托，必直言以谏。",
  ["$wzzz__zhijian2"] = "吾等自以国之安危为本分。",
}

zhijian:addEffect("active", {
  anim_type = "support",
  card_num = 1,
  target_num = 1,
  prompt = "#zhijian",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and #selected_cards == 1 and to_select ~= player and
      to_select:canMoveCardIntoEquip(selected_cards[1], true)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardIntoEquip(target, effect.cards[1], zhijian.name, true, player)
    if not player.dead then
      player:drawCards(1, zhijian.name)
    end
  end,
})

zhijian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local ret, benefit = nil, 0
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "use_value")
    ai:selectSkill(self.skill_name, true)
    for _, id in ipairs(cards) do
      ai:selectCard(id, true)
      for _, p in ipairs(ai:getEnabledTargets()) do
        local tmp = ai:getBenefitOfEvents(function(logic)
          logic:moveCardTo(id, Card.PlayerEquip, p, fk.ReasonPut, self.skill_name, nil, true, player)
          logic:drawCards(player, 1)
        end)
        if tmp >= benefit then
          ret, benefit = { { id }, { p } }, tmp
        end
      end
      ai:unSelectAllCards()
    end
    if ret then
      return ret, benefit
    end
  end,
})

return zhijian
