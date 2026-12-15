
local yuli = fk.CreateSkill {
  name = "ofl__yuli",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__yuli"] = "驭雳",
  [":ofl__yuli"] = "锁定技，你造成的伤害改为雷电伤害；防止你受到的雷电伤害；有角色受到雷电伤害后，你摸此伤害数张牌。",
}

yuli:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(yuli.name) and
      data.damageType ~= fk.ThunderDamage
  end,
  on_use = function(self, event, target, player, data)
    data.damageType = fk.ThunderDamage
  end,
})

yuli:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuli.name) and
      data.damageType == fk.ThunderDamage
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

yuli:addEffect(fk.Damaged, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(yuli.name) and
      data.damageType == fk.ThunderDamage
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(data.damage, yuli.name)
  end,
})

return yuli
