
local zhadao = fk.CreateSkill {
  name = "zhadao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zhadao"] = "铡刀",
  [":zhadao"] = "锁定技，你使用【杀】指定一个目标后，你令其防具无效。",

  ["$zhadao"] = "铡刀之下，皆是恶徒。",
}

zhadao:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhadao.name) and
      data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})

return zhadao
