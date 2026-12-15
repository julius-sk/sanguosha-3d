local shiqiang = fk.CreateSkill {
  name = "shiqiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["shiqiang"] = "恃强",
  [":shiqiang"] = "锁定技，当你造成/受到伤害时，若受伤角色/伤害来源的手牌数小于/大于你，则此伤害+1。",
}

shiqiang:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiqiang.name) and
      player:getHandcardNum() > data.to:getHandcardNum()
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

shiqiang:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiqiang.name) and
      data.from and player:getHandcardNum() < data.from:getHandcardNum()
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return shiqiang
