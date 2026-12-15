
local xiongxiang = fk.CreateSkill {
  name = "ofl_qg__xiongxiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__xiongxiang"] = "凶相",
  [":ofl_qg__xiongxiang"] = "锁定技，游戏开始时，你获得并使用<a href=':demon_slayer_sword'>【斩鬼剑】</a>。"..
  "所有角色于你回合内获得的牌均明置并视为【杀】。",
}

xiongxiang:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiongxiang.name) then
      local room = player.room
      local cards = table.filter(room:prepareDeriveCards({ { "demon_slayer_sword", Card.Spade, 6 } }, xiongxiang.name), function (id)
        return room:getCardArea(id) == Card.Void
      end)
      return #cards > 0
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(room:prepareDeriveCards({ { "demon_slayer_sword", Card.Spade, 6 } }, xiongxiang.name), function (id)
      return room:getCardArea(id) == Card.Void
    end)
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, xiongxiang.name, nil, true, player)
    local card = Fk:getCardById(cards[1])
    if table.contains(player:getCardIds("h"), cards[1]) and player:canUseTo(card, player) then
      room:useCard{
        from = player,
        tos = { player },
        card = Fk:getCardById(cards[1]),
      }
    end
  end,
})

xiongxiang:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(xiongxiang.name) and player.room:getCurrent() == player
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.to and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(move.to:getCardIds("h"), info.cardId) then
            room:setCardMark(Fk:getCardById(info.cardId), "ofl_qg__xiongxiang-inhand", 1)
          end
        end
      end
    end
  end,
})

xiongxiang:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player)
    return card:getMark("ofl_qg__xiongxiang-inhand") > 0
  end,
  view_as = function(self, player, card)
    local c = Fk:cloneCard("slash", card.suit, card.number)
    c.skillName = xiongxiang.name
    return c
  end,
})

xiongxiang:addEffect("visibility", {
  card_visible = function(self, player, card)
    if card:getMark("ofl_qg__xiongxiang-inhand") > 0 then
      return true
    end
  end,
})

return xiongxiang
