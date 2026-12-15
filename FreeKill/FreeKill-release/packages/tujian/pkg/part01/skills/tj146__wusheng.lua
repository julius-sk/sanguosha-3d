-- General: tj146__guansuo (关索)  Skill: tj146__wusheng (武圣)
-- original
local wusheng = fk.CreateSkill {
  name = "tj146__wusheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj146__wusheng"] = "武圣",
  [":tj146__wusheng"] = "锁定技，回合开始时，你获得一张红色【杀】；你使用红色【杀】造成的伤害+1。",
}

wusheng:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wusheng.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- draw pile first, then the discard pile
    local cards = room:getCardsFromPileByRule("slash|.|heart,diamond", 1, "allPiles")
    if #cards > 0 then
      room:obtainCard(player, cards[1], true, fk.ReasonJustMove, player, wusheng.name)
    end
  end,
})

wusheng:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wusheng.name) and data.card and
      data.card.trueName == "slash" and data.card.color == Card.Red and
      player.room.logic:damageByCardEffect()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return wusheng
