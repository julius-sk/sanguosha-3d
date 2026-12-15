
local yanyue = fk.CreateSkill{
  name = "wzzz__yanyue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__yanyue"] = "青龙",
  [":wzzz__yanyue"] = "锁定技，若你的装备区里没有武器牌，你视为装备着【青龙偃月刀】。",
}

yanyue:addEffect(fk.CardEffectCancelledOut, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yanyue.name) and
      data.card.trueName == "slash" and not data.to.dead and
      #player:getEquipments(Card.SubtypeWeapon) == 0 and
      #player:getAvailableEquipSlots(Card.SubtypeWeapon) > 0 and
      Fk.skills["#blade_skill"]:isEffectable(player)
  end,
  on_use = function (self, event, target, player, data)
    Fk.skills["#blade_skill"]:doCost(event, target, player, data)
  end,
})

yanyue:addEffect("atkrange", {
  fixed_func = function (self, from)
    if from:hasSkill(yanyue.name) and #from:getEquipments(Card.SubtypeWeapon) == 0 then
      return 3
    end
  end,
})

return yanyue
