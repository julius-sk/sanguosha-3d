
local zhuhun_active = fk.CreateSkill {
  name = "#zhuhun_active"
}

Fk:loadTranslationTable {
  ["#zhuhun_active"] = "著魂",
}

zhuhun_active:addEffect("active", {
  card_num = 1,
  target_num = 0,
  interaction = function (self, player)
    return UI.ComboBox { choices = self.generals }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(self.cards, to_select)
  end,
})

return zhuhun_active
