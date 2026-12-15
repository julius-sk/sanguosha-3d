
local niechou = fk.CreateSkill {
  name = "ofl_evil__niechou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_evil__niechou"] = "孽仇",
  [":ofl_evil__niechou"] = "锁定技，当你受到其他角色造成的伤害后，伤害来源失去1点体力。",
}

niechou:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(niechou.name) and
      data.from and data.from ~= player and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.from } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(data.from, 1, niechou.name, player)
  end,
})

return niechou