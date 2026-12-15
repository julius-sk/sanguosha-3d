
local tiemian = fk.CreateSkill {
  name = "tiemian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tiemian"] = "铁面",
  [":tiemian"] = "锁定技，你的装备区没有防具牌时，视为你装备着【仁王盾】。",

  ["$tiemian"] = "铁面无私，刚正不阿。",
}

tiemian:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:hasSkill(tiemian.name) and
      #player:getEquipments(Card.SubtypeArmor) == 0 and
      data.card.trueName == "slash" and data.card.color == Card.Black and
      Fk.skills["#nioh_shield_skill"] ~= nil and Fk.skills["#nioh_shield_skill"]:isEffectable(player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./packages/standard_cards/audio/card/nioh_shield")
    room:setEmotion(player, "./packages/standard_cards/image/anim/nioh_shield")
    data:setNullified(player)
  end,
})

return tiemian
