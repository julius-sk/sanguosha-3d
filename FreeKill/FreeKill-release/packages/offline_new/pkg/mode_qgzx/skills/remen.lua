
local remen = fk.CreateSkill {
  name = "remen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["remen"] = "热闷",
  [":remen"] = "锁定技，若你的装备区内没有防具牌，则【南蛮入侵】【万箭齐发】和普通【杀】对你无效。",

  ["$remen"] = "这燥热，真让人烦闷！",
}

remen:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:hasSkill(remen.name) and
      #player:getEquipments(Card.SubtypeArmor) == 0 and
      table.contains({ "slash", "savage_assault", "archery_attack "}, data.card.name)
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(player)
  end,
})

return remen
