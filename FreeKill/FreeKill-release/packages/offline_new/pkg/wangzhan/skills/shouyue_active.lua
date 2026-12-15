
local shouyue_active = fk.CreateSkill({
  name = "#wzzz__shouyue_active",
})

Fk:loadTranslationTable{
  ["#wzzz__shouyue_active"] = "授钺",
}

shouyue_active:addEffect("active", {
  card_num = 0,
  target_num = 2,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return to_select ~= player and to_select.kingdom == "shu" and to_select.hp >= player.hp
    elseif #selected == 1 then
      return selected[1]:inMyAttackRange(to_select)
    end
  end,
})

return shouyue_active
