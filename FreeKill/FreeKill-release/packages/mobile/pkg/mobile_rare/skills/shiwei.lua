
local shiwei = fk.CreateSkill{
  name = "shiwei",
}

Fk:loadTranslationTable{
  ["shiwei"] = "式微",
  [":shiwei"] = "你累积获得七张♣牌后，进入<a href=':yousijing'>“幽思境”</a>直到你翻面。",

  ["@shiwei"] = "式微",
  ["yousijing"] = "幽思境",
  [":yousijing"] = "#\"<b>幽思境</b>\"：每回合结束时，你获得本回合不因使用进入弃牌堆的普通锦囊牌，若其中有♣牌，你再随机获得一张锦囊牌。",
  ["@@yousijing"] = "幽思境",

  ["$shiwei1"] = "难复登台风华貌，唯书大雅作哀吟。",
  ["$shiwei2"] = "自认俗世云中客，却随落英罹尘罗。",
  ["$shiwei3"] = "远地唯幽夜，书罢返釜中。",
  ["$shiwei4"] = "余生仍长寂，自问胡不归？",
}

shiwei:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(shiwei.name) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and
          move.extra_data and (move.extra_data.shiwei or {})[player] then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@shiwei", 0)
    room:setPlayerMark(player, "@@yousijing", 1)
  end,

  can_refresh = function (self, event, target, player, data)
    if player:hasSkill(shiwei.name, true) and player:getMark("@@yousijing") == 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local count = player:getMark("@shiwei")
    local recorded = false
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        count = count + #table.filter(move.moveInfo, function (info)
          return Fk:getCardById(info.cardId).suit == Card.Club
        end)

        if count >= 7 and not recorded then
          recorded = true
          move.extra_data = move.extra_data or {}
          move.extra_data.shiwei = move.extra_data.shiwei or {}
          move.extra_data.shiwei[player] = true
        end
      end
    end

    room:setPlayerMark(player, "@shiwei", count)
  end,
})

shiwei:addEffect(fk.TurnedOver, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@yousijing", 0)
  end,
})

--TODO: 幽思境是单独技能还是延时效果待定
shiwei:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:getMark("@@yousijing") > 0 and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId):isCommonTrick() and
                table.contains(player.room.discard_pile, info.cardId) then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards, yes = {}, false
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId):isCommonTrick() and
              table.contains(room.discard_pile, info.cardId) then
              if Fk:getCardById(info.cardId).suit == Card.Club then
                yes = true
              end
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end
    end, Player.HistoryTurn)
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, "yousijing", nil, false, player)
    if yes and not player.dead then
      cards = room:getCardsFromPileByRule(".|.|.|.|.|trick")
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, "yousijing", nil, false, player)
      end
    end
  end,
})

return shiwei
