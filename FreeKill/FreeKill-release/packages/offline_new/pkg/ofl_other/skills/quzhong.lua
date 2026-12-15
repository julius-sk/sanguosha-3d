
local quzhong = fk.CreateSkill {
  name = "quzhong",
}

Fk:loadTranslationTable{
  ["quzhong"] = "曲终",
  [":quzhong"] = "每个结束阶段，你可以将你本回合弃置的一张牌当【杀】使用，因此判定的〖悲歌〗交换选项中的其与伤害来源。",

  ["#quzhong-slash"] = "曲终：你可以将其中一张牌当【杀】使用，此【杀】发动“悲歌”效果反转",
}

quzhong:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(quzhong.name) and target.phase == Player.Finish and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            if move.toArea == Card.DiscardPile then
              for _, info in ipairs(move.moveInfo) do
                if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                  table.contains(player.room.discard_pile, info.cardId) and
                  #player:getViewAsCardNames(quzhong.name, { "slash" }, { info.cardId }, nil, { bypass_times = true }) > 0 then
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
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                table.contains(room.discard_pile, info.cardId) then
                table.insertIfNeed(cards, info.cardId)
              end
            end
          end
        end
      end
    end, Player.HistoryTurn)
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = quzhong.name,
      prompt = "#quzhong-slash",
      cancelable = true,
      extra_data = {
         bypass_times = true,
         extraUse = true,
      },
      card_filter = {
        n = 1,
        cards = cards,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

return quzhong
