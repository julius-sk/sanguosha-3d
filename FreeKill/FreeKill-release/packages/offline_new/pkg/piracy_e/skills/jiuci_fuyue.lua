
local fuyue = fk.CreateSkill{
  name = "ofl__weisi_fuyue&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_fuyue&"] = "斧钺",
  [":ofl__weisi_fuyue&"] = "你造成的伤害值+X（X为你获得的“九锡”牌数）。",
}

fuyue:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and
      table.contains(player:getTableMark("@[ofl__weisi]"), fuyue.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(#player:getTableMark("@[ofl__weisi]"))
  end,
})

return fuyue
