
local dieyin = fk.CreateSkill {
  name = "ol__dieyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ol__dieyin"] = "叠音",
  [":ol__dieyin"] = "锁定技，每回合限一次，当你一次性至少有两张牌进入弃牌堆后，你选择使用其中一张牌，并获得一张手牌中拥有颜色的牌。",

  ["#ol__dieyin-use"] = "叠音：请使用其中一张牌",

  ["$ol__dieyin1"] = "",
  ["$ol__dieyin2"] = "",
}

dieyin:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(dieyin.name) and player:usedSkillTimes(dieyin.name, Player.HistoryTurn) == 0 and
      player.room:getCurrent() then
      local ids = {}
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          if move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                table.contains(player.room.discard_pile, info.cardId) then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          elseif move.moveReason == fk.ReasonUse then
            local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
            if use_event then
              local cards = {}
              use_event:searchEvents(GameEvent.MoveCards, 1, function (e)
                for _, move2 in ipairs(e.data) do
                  if move2.from == player and move2.moveReason == fk.ReasonUse then
                    for _, info in ipairs(move2.moveInfo) do
                      if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                        table.insertIfNeed(cards, info.cardId)
                      end
                    end
                  end
                end
              end)
              for _, info in ipairs(move.moveInfo) do
                if table.removeOne(cards, info.cardId) and
                  table.contains(player.room.discard_pile, info.cardId) then
                  table.insertIfNeed(ids, info.cardId)
                end
              end
            end
          end
        end
      end
      ids = player.room.logic:moveCardsHoldingAreaCheck(ids)
      return #ids >= 2
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              table.contains(room.discard_pile, info.cardId) then
              table.insertIfNeed(ids, info.cardId)
            end
          end
        elseif move.moveReason == fk.ReasonUse then
          local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
          if use_event then
            local cards = {}
            use_event:searchEvents(GameEvent.MoveCards, 1, function (e)
              for _, move2 in ipairs(e.data) do
                if move2.from == player and move2.moveReason == fk.ReasonUse then
                  for _, info in ipairs(move2.moveInfo) do
                    if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                      table.insertIfNeed(cards, info.cardId)
                    end
                  end
                end
              end
            end)
            for _, info in ipairs(move.moveInfo) do
              if table.removeOne(cards, info.cardId) and
                table.contains(room.discard_pile, info.cardId) then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          end
        end
      end
    end
    ids = room.logic:moveCardsHoldingAreaCheck(ids)
    local use = room:askToUseRealCard(player, {
      skill_name = dieyin.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#ol__dieyin-use",
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      cancelable = false,
      expand_pile = ids,
    })
    if use and not player:isKongcheng() then
      local colors = {}
      for _, id in ipairs(player:getCardIds("h")) do
        table.insertIfNeed(colors, Fk:getCardById(id):getColorString())
      end
      local card = room:getCardsFromPileByRule(".|.|"..table.concat(colors, ","))
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, dieyin.name, nil, false, player)
    end
  end,
})

return dieyin
