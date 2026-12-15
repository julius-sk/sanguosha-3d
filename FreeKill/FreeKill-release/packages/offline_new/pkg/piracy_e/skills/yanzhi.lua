
local yanzhi = fk.CreateSkill{
  name = "ofl__yanzhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__yanzhi"] = "魇志",
  [":ofl__yanzhi"] = "锁定技，你造成和受到的伤害改为体力流失；有角色失去体力后，你摸一张牌。",
}

yanzhi:addEffect(fk.PreDamage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yanzhi.name) and
      (target == player or (data.from and data.from ~= player and data.to == player))
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(data.to, data.damage, yanzhi.name)
    data:preventDamage()
  end,
})

yanzhi:addEffect(fk.HpLost, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(yanzhi.name)
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, yanzhi.name)
  end,
})

return yanzhi
