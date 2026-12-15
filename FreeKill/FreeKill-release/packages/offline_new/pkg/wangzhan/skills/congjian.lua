local congjian = fk.CreateSkill{
  name = "wzzz__congjian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__congjian"] = "从谏",
  [":wzzz__congjian"] = "锁定技，你于回合外造成的伤害+1；你于回合内受到的伤害+1。",

  ["$wzzz__congjian1"] = "听君荐言，取为王，保宗嗣！",
  ["$wzzz__congjian2"] = "从谏良计，可得自保。",
}

congjian:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(congjian.name) and player.room.current == player
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

congjian:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(congjian.name) and player.room.current ~= player
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return congjian
