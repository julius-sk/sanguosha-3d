
local shefuc = fk.CreateSkill {
  name = "cqym__shefuc",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["cqym__shefuc"] = "慑伏",
  [":cqym__shefuc"] = "锁定技，你的牌造成的伤害改为X，其他角色的牌对你造成的伤害改为X（X为当前游戏轮数且至多为3）。",

  ["$cqym__shefuc1"] = "刘备！你一介织鞋贩夫，凭什么在这耀武扬威啊？",
  ["$cqym__shefuc2"] = "爷们水里进火里出，是响当当的铁汉子、硬骨头！",
}

shefuc:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shefuc.name) and
      target and data.card and (target == player or data.to == player)
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(math.min(3, player.room:getBanner("RoundCount")) - data.damage)
  end,
})

return shefuc
