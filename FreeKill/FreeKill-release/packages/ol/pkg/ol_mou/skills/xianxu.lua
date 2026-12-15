
local xianxu = fk.CreateSkill {
  name = "xianxu",
}

Fk:loadTranslationTable{
  ["xianxu"] = "贤恤",
  [":xianxu"] = "你失去过牌的回合结束时（不因使用），你可以将本回合未造成过伤害的伤害牌分配给任意角色各一张。",

  ["#xianxu-give"] = "贤恤：你可以将这些牌分配给任意角色各一张",

  ["$xianxu1"] = "",
  ["$xianxu2"] = "",
}

xianxu:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xianxu.name) and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason ~= fk.ReasonUse then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0 and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile then
            if move.moveReason == fk.ReasonUse then
              local use_event = e:findParent(GameEvent.UseCard)
              if use_event and not use_event.data.damageDealt then
                for _, info in ipairs(move.moveInfo) do
                  if table.contains(Card:getIdList(use_event.data.card), info.cardId) and
                    Fk:getCardById(info.cardId).is_damage_card and table.contains(player.room.discard_pile, info.cardId) then
                    return true
                  end
                end
              end
            else
              for _, info in ipairs(move.moveInfo) do
                if Fk:getCardById(info.cardId).is_damage_card and table.contains(player.room.discard_pile, info.cardId) then
                  return true
                end
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          if move.moveReason == fk.ReasonUse then
            local use_event = e:findParent(GameEvent.UseCard)
            if use_event and not use_event.data.damageDealt then
              for _, info in ipairs(move.moveInfo) do
                if table.contains(Card:getIdList(use_event.data.card), info.cardId) and
                  Fk:getCardById(info.cardId).is_damage_card and table.contains(room.discard_pile, info.cardId) then
                  table.insertIfNeed(cards, info.cardId)
                end
              end
            end
          else
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId).is_damage_card and table.contains(room.discard_pile, info.cardId) then
                table.insertIfNeed(cards, info.cardId)
              end
            end
          end
        end
      end
    end, Player.HistoryTurn)
    local result = room:askToYiji(player, {
      cards = cards,
      targets = room:getAlivePlayers(false),
      skill_name = xianxu.name,
      min_num = 0,
      max_num = #cards,
      single_max = 1,
      prompt = "#xianxu-give",
      expand_pile = cards,
      skip = true,
    })
    for _, ids in pairs(result) do
      if #ids > 0 then
        event:setCostData(self, { extra_data = result })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:doYiji(event:getCostData(self).extra_data, player, xianxu.name)
  end,
})

return xianxu
