
local manjia = fk.CreateSkill {
  name = "manjia",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["manjia"] = "蛮甲",
  [":manjia"] = "锁定技，若你的装备区内没有防具牌，则你视为装备了【藤甲】。",
}

manjia:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:hasSkill(manjia.name) and
      #player:getEquipments(Card.SubtypeArmor) == 0 and
      table.contains({ "slash", "savage_assault", "archery_attack "}, data.card.name) and
      Fk.skills["#vine_skill"] ~= nil and Fk.skills["#vine_skill"]:isEffectable(player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./packages/maneuvering/audio/card/vine")
    room:setEmotion(player, "./packages/maneuvering/image/anim/vine")
    data:setNullified(player)
  end,
})

manjia:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(manjia.name) and
      #player:getEquipments(Card.SubtypeArmor) == 0 and
      data.damageType == fk.FireDamage and
      Fk.skills["#vine_skill"] ~= nil and Fk.skills["#vine_skill"]:isEffectable(player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./packages/maneuvering/audio/card/vineburn")
    room:setEmotion(player, "./packages/maneuvering/image/anim/vineburn")
    data:changeDamage(1)
  end,
})

return manjia
