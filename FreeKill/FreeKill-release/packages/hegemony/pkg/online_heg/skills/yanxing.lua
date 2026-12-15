
local yanxing = fk.CreateSkill{
  name = "ol_heg__yanxing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ol_heg__yanxing"] = "雁形",
  [":ol_heg__yanxing"] = "阵法技，若你处于队列，队列中的角色使用【杀】指定距离1以内的角色不能被响应；"..
  "若你被围攻，你使用【杀】对围攻角色造成的伤害+1。",

  ["$ol_heg__yanxing1"] = "",
  ["$ol_heg__yanxing2"] = "",
}

local H = require "packages.hegemony.util"

yanxing:addEffect("arraysummon", {
  array_type = "formation",
})

yanxing:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasShownSkill(yanxing.name) and
      data.card.trueName == "slash" and
      H.inFormationRelation(player, target) and
      target:compareDistance(data.to, 1, "<=")
  end,
  on_use = function (self, event, target, player, data)
    data:setDisresponsive(data.to)
  end,
})

yanxing:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasShownSkill(yanxing.name) and
      data.card and data.card.trueName == "slash" and
      H.inSiegeRelation(data.to, data.to, player)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return yanxing
