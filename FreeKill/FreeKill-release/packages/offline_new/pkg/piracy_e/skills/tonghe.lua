
local tonghe = fk.CreateSkill {
  name = "tonghe",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tonghe"] = "统合",
  [":tonghe"] = "限定技，出牌阶段，你可以令你使用的牌堆和弃牌堆改为独立的牌堆和弃牌堆，然后获得所有因〖豪征〗移出游戏的牌，"..
  "本局游戏你的手牌数始终为1。",

  ["#tonghe"] = "统合：令你使用独立牌堆和弃牌堆，手牌数恒为1！",
}

tonghe:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tonghe",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(tonghe.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:setPlayerMark(player, tonghe.name, 1)
    local cards = room:getBanner("haozheng") or {}
    room:setBanner("haozheng", nil)
    cards = table.filter(cards, function(id)
      return room:getCardArea(id) == Card.Void
    end)
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tonghe.name, nil, false, player)
    end
  end
})

tonghe:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tonghe.name) and player:getMark(tonghe.name) > 0 and player:getHandcardNum() ~= 1 and
      player:usedEffectTimes(self.name, Player.HistoryTurn) < 20 then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        elseif move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local num = 1 - player:getHandcardNum()
    if num > 0 then
      player:drawCards(num, tonghe.name)
    elseif num < 0 then
      room:askToDiscard(player, {
        min_num = -num,
        max_num = -num,
        include_equip = false,
        skill_name = tonghe.name,
        cancelable = false,
      })
    end
  end,
})

tonghe:addEffect(fk.BeforeCardsMove, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark(tonghe.name) > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local discard_pile = room:getBanner("tonghe_discard_pile") or {}
    discard_pile = table.filter(discard_pile, function (id)
      return room:getCardArea(id) == Card.Void
    end)
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              move.toArea = Card.Void
              table.insertIfNeed(discard_pile, info.cardId)
            end
          end
        elseif move.from == nil then
          if table.contains({ fk.ReasonUse, fk.ReasonResponse }, move.moveReason) then
            local parent_event = room.logic:getCurrentEvent().parent
            if parent_event ~= nil then
              local card_ids = {}
              if parent_event.event == GameEvent.UseCard or parent_event.event == GameEvent.RespondCard then
                local use = parent_event.data
                if use.from == player then
                  parent_event:searchEvents(GameEvent.MoveCards, 1, function(e2)
                    if e2.parent and e2.parent.id == parent_event.id then
                      for _, move2 in ipairs(e2.data) do
                        if move2.from == player and move2.moveReason == move.moveReason then
                          for _, info in ipairs(move2.moveInfo) do
                            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                              move.toArea = Card.Void
                              table.insertIfNeed(card_ids, info.cardId)
                            end
                          end
                        end
                      end
                    end
                  end)
                end
              end
              if #card_ids > 0 then
                for _, info in ipairs(move.moveInfo) do
                  if info.fromArea == Card.Processing and table.contains(card_ids, info.cardId) then
                    table.insertIfNeed(discard_pile, info.cardId)
                  end
                end
              end
            end
          elseif move.moveReason == fk.ReasonPindian then
            local pindian_event = room.logic:getCurrentEvent():findParent(GameEvent.Pindian)
            if pindian_event then
              local card_ids = {}
              pindian_event:searchEvents(GameEvent.MoveCards, 1, function(e2)
                if e2.parent and e2.parent.id == pindian_event.id then
                  for _, move2 in ipairs(e2.data) do
                    if move2.from == player and move2.moveReason == fk.ReasonPindian and move2.toArea == Card.Processing then
                      for _, info in ipairs(move2.moveInfo) do
                        if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
                          table.insertIfNeed(card_ids, info.cardId)
                        end
                      end
                    end
                  end
                end
              end)
              if #card_ids > 0 then
                for _, info in ipairs(move.moveInfo) do
                  if info.fromArea == Card.Processing and table.contains(card_ids, info.cardId) then
                    move.toArea = Card.Void
                    table.insertIfNeed(discard_pile, info.cardId)
                  end
                end
              end
            end
          end
        end
      end
    end
    room:setBanner("tonghe_discard_pile", discard_pile)
  end,
})

local function shuffleDrawPile(room)
  local draw_pile = room:getBanner("tonghe_draw_pile") or {}
  draw_pile = table.filter(draw_pile, function (id)
    return room:getCardArea(id) == Card.Void
  end)
  local discard_pile = room:getBanner("tonghe_discard_pile") or {}
  discard_pile = table.filter(discard_pile, function (id)
    return room:getCardArea(id) == Card.Void
  end)
  room:shuffleTable(discard_pile)
  table.insertTable(draw_pile, discard_pile)
  -- room:doBroadcastNotify("ShuffleDrawPile", draw_pile)
  room:setBanner("tonghe_draw_pile", draw_pile)
  room:setBanner("tonghe_discard_pile", {})
  room.logic:trigger(fk.AfterDrawPileShuffle, nil, {})
end

tonghe:addEffect(fk.BeforeDrawCard, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark(tonghe.name) > 0 and data.num > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local draw_pile = room:getBanner("tonghe_draw_pile") or {}
    draw_pile = table.filter(draw_pile, function (id)
      return room:getCardArea(id) == Card.Void
    end)
    if #draw_pile < data.num then
      shuffleDrawPile(room)
      draw_pile = table.filter(room:getBanner("tonghe_draw_pile") or {}, function (id)
        return room:getCardArea(id) == Card.Void
      end)
      if #draw_pile < data.num and not room:getBanner("SkipNoCardDraw") then
        room:sendLog{
          type = "#NoCardDraw",
          toast = true,
        }
        room:gameOver("")
        return
      end
    end
    draw_pile = room:getBanner("tonghe_draw_pile") or {}
    draw_pile = table.filter(draw_pile, function (id)
      return room:getCardArea(id) == Card.Void
    end)
    local i, j = 1, data.num
    if data.fromPlace == "bottom" then
      i = #draw_pile + 1 - data.num
      j = #draw_pile
    end
    data.num = 0
    local cardIds = table.slice(room:getBanner("tonghe_draw_pile") or {}, i, j + 1)
    for _, id in ipairs(cardIds) do
      table.removeOne(draw_pile, id)
    end
    room:setBanner("tonghe_draw_pile", draw_pile)
    room:moveCardTo(cardIds, Card.PlayerHand, player, fk.ReasonDraw, data.skillName)
  end,
})

return tonghe
