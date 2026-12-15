
local hunjun = fk.CreateSkill({
  name = "hunjun",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["hunjun"] = "昏君",
  [":hunjun"] = "锁定技，你脱离濒死状态后，令你进入濒死状态的角色弃置所有牌。",

  ["$hunjun1"] = "我本将心向明月，奈何明月照沟渠。",
  ["$hunjun2"] = "打我？你号没了。",
}

hunjun:addEffect(fk.AfterDying, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hunjun.name) and
      data.damage and data.damage.from
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.damage.from } })
  end,
  on_use = function(self, event, target, player, data)
    data.damage.from:throwAllCards("he", hunjun.name)
  end,
})

return hunjun
