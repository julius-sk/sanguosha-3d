
local mingshi = fk.CreateSkill {
  name = "ofl__mingshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__mingshi"] = "名士",
  [":ofl__mingshi"] = "锁定技，若你的装备区里没有防具牌，属性【杀】对你无效。",

  ["$ofl__mingshi1"] = "孔门之后，忠孝为先。",
  ["$ofl__mingshi2"] = "名士之风，仁义高洁。",
}

mingshi:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mingshi.name) and
      data.card.trueName == "slash" and data.to == player and
      data.card.damage_type ~= fk.NormalDamage and #player:getEquipments(Card.SubtypeArmor) == 0
  end,
  on_use = function (self, event, target, player, data)
    data:setNullified(player)
  end,
})

return mingshi
