
local roulin = fk.CreateSkill {
  name = "ty_m__roulin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__roulin"] = "肉林",
  [":ty_m__roulin"] = "锁定技，你对女性角色使用的【杀】和女性角色对你使用【杀】均需使用两张【闪】才能抵消。"..
  "你对女性角色造成伤害或女性角色对你造成伤害后，你摸一张牌。",

  ["$ty_m__roulin1"] = "美人儿，来，香一个~~",
  ["$ty_m__roulin2"] = "食色，性也~~",
}

roulin:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(roulin.name) and
      data.card.trueName == "slash" and data.to:isFemale()
  end,
  on_use = function(self, event, target, player, data)
    data:setResponseTimes(2)
  end,
})

roulin:addEffect(fk.TargetConfirmed, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(roulin.name) and
      data.card.trueName == "slash" and data.from:isFemale()
  end,
  on_use = function(self, event, target, player, data)
    data:setResponseTimes(2)
  end,
})

roulin:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(roulin.name) and
      data.to:isFemale()
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, roulin.name)
  end,
})

roulin:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(roulin.name) and
      data.from and data.from:isFemale()
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, roulin.name)
  end,
})

return roulin
