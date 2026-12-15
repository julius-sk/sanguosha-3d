
local jinqu = fk.CreateSkill {
  name = "ofl_ex__jinqu",
}

Fk:loadTranslationTable{
  ["ofl_ex__jinqu"] = "进趋",
  [":ofl_ex__jinqu"] = "结束阶段，你可以选择一名本回合弃置过非伤害牌的其他角色，对其依次使用弃牌堆中本回合弃置的伤害牌，否则你摸等同于这些牌数张牌。",

  ["#ofl_ex__jinqu-choose"] = "进趋：选择一名角色，对其使用弃牌堆中本回合弃置的伤害牌（%arg张），或点“取消”摸等量牌",
}

jinqu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jinqu.name) and player.phase == Player.Finish then
      local targets, cards = {}, {}
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.moveReason == fk.ReasonDiscard then
            if move.from and move.from ~= player then
              for _, info in ipairs(move.moveInfo) do
                if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                  not info.beforeCard.is_damage_card then
                  table.insertIfNeed(targets, move.from)
                  break
                end
              end
            end
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId).is_damage_card and
                table.contains(player.room.discard_pile, info.cardId) then
                table.insertIfNeed(cards, info.cardId)
              end
            end
          end
        end
      end, Player.HistoryTurn)
      if #cards > 0 then
        event:setCostData(self, { targets = targets, cards = cards })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getCostData(self).targets
    local cards = event:getCostData(self).cards
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl_ex__jinqu-choose:::"..#cards,
      skill_name = jinqu.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to, cards = cards })
    else
      event:setCostData(self, { cards = cards })
    end
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos
    local cards = event:getCostData(self).cards or {}
    if tos then
      local to = tos[1]
      while not player.dead and not to.dead and #cards > 0 do
        local id = cards[1]
        table.remove(cards, 1)
        local card = Fk:getCardById(id)
        if player:canUseTo(card, to, { bypass_distances = true, bypass_times = true }) then
          room:useCard{
            from = player,
            tos = { to },
            card = card,
          }
          cards = table.filter(cards, function (c)
            return table.contains(room.discard_pile, c)
          end)
        end
      end
    else
      player:drawCards(#cards, jinqu.name)
    end
  end,
})

return jinqu
