local yijiandingliao_active = fk.CreateSkill{
  name = "#connect_everything_active",
}

Fk:loadTranslationTable{
  ["#connect_everything_active"] = "万物智联",
}

yijiandingliao_active:addEffect("active", {
  card_num = 1,
  target_num = 1,
  expand_pile = function (self, player)
    return self.all_cards
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(self.cards, to_select)
  end,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0 and #selected_cards == 1 and
      #to_select:getAvailableEquipSlots(Fk:getCardById(selected_cards[1]).sub_type) -
      #table.filter(self.result[tostring(to_select.id)] or {}, function (id)
        return Fk:getCardById(id).sub_type == Fk:getCardById(selected_cards[1]).sub_type
      end)  > 0
  end,
})

return yijiandingliao_active
