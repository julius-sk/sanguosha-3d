
local zongxuan = fk.CreateSkill{
  name = "wzzz__zongxuan",
}

Fk:loadTranslationTable{
  ["wzzz__zongxuan"] = "纵玄",
  [":wzzz__zongxuan"] = "当你的牌因弃置而置入弃牌堆后，或你上家的牌于每回合首次因弃置而置入弃牌堆后，"..
  "你可以将其中一张锦囊牌交给一名其他角色，且可以将其余任意张牌置于牌堆顶。"..
  "出牌阶段限一次，你可以摸一张牌并将一张牌置于牌堆顶。",

  ["#wzzz__zongxuan"] = "纵玄：你可以摸一张牌，然后将一张牌置于牌堆顶",
  ["#wzzz__zongxuan-invoke"] = "纵玄：将任意数量的弃牌置于牌堆顶",
  ["#wzzz__zongxuan-give"] = "纵玄：你可以将其中一张锦囊牌交给一名其他角色",

  ["$wzzz__zongxuan1"] = "易字从日下月，此乃自然之理。",
  ["$wzzz__zongxuan2"] = "笔著太玄十四卷，继往圣之学。",
}

zongxuan:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#wzzz__zongxuan",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, use)
    local player = use.from
    player:drawCards(1, zongxuan.name)
    if player:isNude() then return end
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = zongxuan.name,
      cancelable = false,
      prompt = "#m_ex__zongxuan-put",
    })
    room:moveCardTo(card, Card.DrawPile, nil, fk.ReasonPut, zongxuan.name, nil, false, player)
  end,
})

zongxuan:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zongxuan.name) then
      local cards1, cards2 = {}, {}
      local room = player.room
      local last_player
      local mark = 0
      local move_event = room.logic:getCurrentEvent():findParent(GameEvent.MoveCards, true)
      if not player:isRemoved() then
        last_player = player:getLastAlive(false)
        if last_player == player or move_event == nil then
          last_player = nil
        else
          mark = player:getMark("wzzz__zongxuan_record-turn")
          if mark ~= 0 and mark ~= move_event.id then
            last_player = nil
          end
        end
      end
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
          if move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                room:getCardArea(info.cardId) == Card.DiscardPile then
                table.insertIfNeed(cards1, info.cardId)
              end
            end
          elseif last_player and move.from == last_player then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                room:getCardArea(info.cardId) == Card.DiscardPile then
                table.insertIfNeed(cards2, info.cardId)
              end
            end
          end
        end
      end
      cards1 = room.logic:moveCardsHoldingAreaCheck(cards1)
      cards2 = room.logic:moveCardsHoldingAreaCheck(cards2)
      if #cards2 > 0 and move_event then
        room:setPlayerMark(player, "wzzz__zongxuan_record-turn",  move_event.id)
        table.insertTable(cards1, cards2)
      end
      if #cards1 > 0 then
        event:setCostData(self, { cards = cards1 })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    local tricks = table.filter(cards, function (id)
      return Fk:getCardById(id).type == Card.TypeTrick
    end)
    if #tricks > 0 and #room:getOtherPlayers(player, false) > 0 then
      local to, card = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 1,
        max_card_num = 1,
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        pattern = tostring(Exppattern{ id = tricks }),
        skill_name = zongxuan.name,
        prompt = "#wzzz__zongxuan-give",
        cancelable = true,
        expand_pile = cards,
      })
      if #to > 0 and #card > 0 then
        table.removeOne(cards, card[1])
        room:moveCardTo(card, Card.PlayerHand, to[1], fk.ReasonGive, zongxuan.name, nil, true, player)
        cards = room.logic:moveCardsHoldingAreaCheck(cards)
        if #cards == 0 then return end
      end
    end
    if #cards > 1 then
      cards = room:askToArrangeCards(player, {
        skill_name = zongxuan.name,
        card_map = { cards, "pile_discard","Top" },
        prompt = "#wzzz__zongxuan-invoke",
        free_arrange = true,
        box_size = 7,
        min_limit = { 0, 1 },
      })[2]
    end
    room:sendLog{
      type = "#PutKnownCardtoDrawPile",
      from = player.id,
      card = cards,
    }
    room:moveCardTo(table.reverse(cards), Card.DrawPile, nil, fk.ReasonPut, zongxuan.name, nil, true, player)
  end,
})

zongxuan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "wzzz__zongxuan_record-turn", 0)
end)

return zongxuan