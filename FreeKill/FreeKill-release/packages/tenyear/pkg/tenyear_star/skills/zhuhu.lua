
local zhuhu = fk.CreateSkill {
  name = "zhuhu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zhuhu"] = "逐虎",
  [":zhuhu"] = "锁定技，当一回合内进入弃牌堆的牌花色增加至2或4时，你亮出牌堆顶两张牌，然后获得其中与本回合进入过弃牌堆的牌花色相同牌。",

  ["@[suits]zhuhu-turn"] = "逐虎",

  ["$zhuhu1"] = "",
  ["$zhuhu2"] = "",
}

zhuhu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhuhu.name) then
      local mark = player:getTableMark("@[suits]zhuhu-turn")
      if #mark > 3 then return false end
      local suits = {}
      local suit = Card.NoSuit
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            suit = Fk:getCardById(info.cardId).suit
            if suit ~= Card.NoSuit and not table.contains(mark, suit) then
              table.insertIfNeed(suits, suit)
            end
          end
        end
      end
      if #suits > 0 then
        event:setCostData(self, { choice = suits })
        return true
      end
    end
  end,
  on_trigger = function (self, event, target, player, data)
    local suits = event:getCostData(self).choice
    local mark = player:getTableMark("@[suits]zhuhu-turn")
    table.insertTable(mark, suits)
    player.room:setPlayerMark(player, "@[suits]zhuhu-turn", mark)
    if #mark == 2 or #mark == 4 then
      self:doCost(event, target, player, data)
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getNCards(2)
    local ids = table.filter(cards, function (id)
      return table.contains(player:getTableMark("@[suits]zhuhu-turn"), Fk:getCardById(id).suit)
    end)
    room:turnOverCardsFromDrawPile(player, cards, zhuhu.name)
    room:delay(1200)
    if #ids > 0 then
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, zhuhu.name, nil, true, player)
    end
    room:cleanProcessingArea(cards)
  end,
})

return zhuhu
