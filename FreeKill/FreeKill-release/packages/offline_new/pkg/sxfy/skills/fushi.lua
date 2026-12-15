local fushi = fk.CreateSkill{
  name = "sxfy__fushi",
}

Fk:loadTranslationTable{
  ["sxfy__fushi"] = "缚豕",
  [":sxfy__fushi"] = "一名角色每回合首次使用的【杀】结算完成后，若你与其距离1以内，你获得此牌。"..
  "你可以将任意张【杀】当一张可以指定至多等量名目标的【杀】使用。",

  ["#sxfy__fushi"] = "缚豕：将任意张【杀】当一张可以指定至多等量名目标的【杀】使用",
}

fushi:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#sxfy__fushi",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
  },
  card_filter = function(self, player, to_select, selected)
    return Fk:getCardById(to_select).trueName == "slash"
  end,
  view_as = function(self, player, cards)
    if #cards == 0 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = fushi.name
    card:addSubcards(cards)
    return card
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})

fushi:addEffect("targetmod", {
  extra_target_func = function(self, player, skill, card)
    if card and table.contains(card.skillNames, fushi.name) then
      return #Card:getIdList(card) - 1
    end
  end,
})

fushi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(fushi.name) and data.card.trueName == "slash" and
      player:distanceTo(target) <= 1 and
      player.room:getCardArea(data.card) == Card.Processing then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from == target and use.card.trueName == "slash"
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, fushi.name, nil, true, player)
  end,
})

return fushi
