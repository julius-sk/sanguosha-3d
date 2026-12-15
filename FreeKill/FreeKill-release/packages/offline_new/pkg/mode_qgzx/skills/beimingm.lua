
local beimingm = fk.CreateSkill {
  name = "beimingm",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["beimingm"] = "悲鸣",
  [":beimingm"] = "锁定技，当你死亡时，你令杀死你的角色弃置所有手牌。",
}

beimingm:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(beimingm.name, false, true) and
      data.killer and not data.killer.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.killer } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data.killer:throwAllCards("h", beimingm.name)
  end,
})

return beimingm
