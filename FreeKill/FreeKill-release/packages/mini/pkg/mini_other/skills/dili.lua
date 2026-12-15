
local dili = fk.CreateSkill{
  name = "mini__dili",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__dili"] = "地理",
  [":mini__dili"] = "锁定技，其他角色回合开始时，你展示牌堆顶一张牌称为“舆图”，然后获得此牌，此牌标记展示到当前回合结束。",

  ["@mini__dili-turn"] = "舆图",
}

dili:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target ~= player and player:hasSkill(dili.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getNCards(1)
    room:turnOverCardsFromDrawPile(player, card, dili.name)
    room:setPlayerMark(player, "@mini__dili-turn", Fk:getCardById(card[1]):getColorString())
    room:delay(1200)
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, dili.name, nil, true, player)
  end,
})

return dili
