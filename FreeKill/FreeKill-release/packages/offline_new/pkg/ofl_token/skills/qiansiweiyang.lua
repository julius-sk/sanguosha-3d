
local qiansiweiyang = fk.CreateSkill {
  name = "#qiansiweiyang_skill",
  attached_equip = "qiansiweiyang",
}

qiansiweiyang:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiansiweiyang.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and not data.card.is_passive
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qiansiweiyang.name,
      prompt = "#qiansiweiyang-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    data.additionalEffect = (data.additionalEffect or 0) + 1
    player.room:changeMaxHp(player, -1)
  end,
})

qiansiweiyang:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiansiweiyang.name) and
      player:getMark("qiansiweiyang") ~= 0 and not player.room:getPlayerById(player:getMark("qiansiweiyang")).dead and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(player.room.discard_pile, info.cardId) then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(room.discard_pile, info.cardId) then
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end
    end, Player.HistoryTurn)
    local src = room:getPlayerById(player:getMark("qiansiweiyang"))
    room:moveCardTo(cards, Card.PlayerHand, src, fk.ReasonJustMove, qiansiweiyang.name, nil, false, src)
  end,
})

return qiansiweiyang
