local tianxiang_active = fk.CreateSkill {
  name = "#ofl_ex__tianxiang_active",
}

Fk:loadTranslationTable{
  ["#ofl_ex__tianxiang_active"] = "天香",
}

tianxiang_active:addEffect("active", {
  card_num = 1,
  target_num = 1,
  expand_pile = function (self, player)
    return table.filter(self.cards, function (id)
      return not table.contains(player:getCardIds("h"), id)
    end)
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return #selected == 0 and table.contains(self.cards, to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and #selected_cards == 1 and
      Fk:currentRoom():getCardOwner(selected_cards[1]) ~= to_select
  end,
})

return tianxiang_active
