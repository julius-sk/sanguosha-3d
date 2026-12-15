
local jingshi_active = fk.CreateSkill {
  name = "#jingshi_active"
}

Fk:loadTranslationTable {
  ["#jingshi_active"] = "经世",
}

jingshi_active:addEffect("active", {
  card_num = 1,
  target_num = 0,
  interaction = function (self, player)
    return UI.ComboBox { choices = self.generals }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(self.expand_pile, to_select) and
      Fk:getCardById(to_select):getMark("zhuhun_shown") == 0
  end,
})

return jingshi_active
