
local shengteng = fk.CreateSkill {
  name = "mini__shengteng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__shengteng"] = "升腾",
  [":mini__shengteng"] = "锁定技，准备阶段，你获得一张火【杀】。当你对其他角色造成1点火焰伤害后，你摸一张牌。",

  ["$mini__shengteng1"] = "你倒霉的时间到了！",
  ["$mini__shengteng2"] = "你做的事情违逆天意，受挫是必然的！",
}

shengteng:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shengteng.name) and player.phase == Player.Start
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = room:getCardsFromPileByRule(".|.|.|.|fire__slash")
    if #card == 0 then
      card = room:getCardsFromPileByRule(".|.|.|.|fire__slash", 1, "discardPile")
    end
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, shengteng.name, nil, false, player)
    end
  end,
})

shengteng:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
     return target == player and player:hasSkill(shengteng.name) and
      data.to ~= player and data.damageType == fk.FireDamage
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(data.damage, shengteng.name)
  end,
})

return shengteng
