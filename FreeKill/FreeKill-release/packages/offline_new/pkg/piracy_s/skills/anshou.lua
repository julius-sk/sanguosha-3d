
local anshou = fk.CreateSkill {
  name = "ofl_evil__anshou",
}

Fk:loadTranslationTable{
  ["ofl_evil__anshou"] = "暗狩",
  [":ofl_evil__anshou"] = "当你使用【杀】对距离为1的目标角色造成伤害时，你防止此伤害，然后该角色减少1点体力上限。",
}

anshou:addEffect(fk.DetermineDamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(anshou.name) and player:distanceTo(data.to) == 1 and
      data.card and data.card.trueName == "slash" and player.room.logic:damageByCardEffect()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    player.room:changeMaxHp(data.to, -1)
  end,
})

return anshou
