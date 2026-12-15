
local jihe = fk.CreateSkill {
  name = "mini__jihe",
}

Fk:loadTranslationTable{
  ["mini__jihe"] = "几何",
  [":mini__jihe"] = "当你使用X点数的牌时，此牌不可响应。",
}

jihe:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jihe.name) and
      table.contains(player:getTableMark("mini__hanshu"), data.card.number)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive()
  end,
})

return jihe
