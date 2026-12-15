
local zhongchun = fk.CreateSkill {
  name = "zhongchun",
}

Fk:loadTranslationTable{
  ["zhongchun"] = "忠纯",
  [":zhongchun"] = "一名角色的结束阶段，你可以从弃牌堆中选择一张其本回合弃置的牌，令其获得且其可以使用之。",

  ["#zhongchun-invoke"] = "忠纯：选择一张 %dest 弃置的牌，令其获得且可以使用之",
  ["#zhongchun-use"] = "忠纯：你可以使用这张牌",

  ["$zhongchun1"] = "臣追先帝殊遇，定报之于陛下也。",
  ["$zhongchun2"] = "陛下若有疑困，臣定知无不言。",
}

zhongchun:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhongchun.name) and target.phase == Player.Finish and not target.dead and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == target and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                table.contains(player.room.discard_pile, info.cardId) then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhongchun.name,
      prompt = "#zhongchun-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.from == target and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end
    end, Player.HistoryTurn)
    local card = room:askToChooseCard(player, {
      target = player,
      flag = { card_data = {{ "pile_discard", cards }} },
      skill_name = zhongchun.name,
      prompt = "#zhongchun-invoke::"..target.id,
    })
    room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonJustMove, zhongchun.name, nil, false, player)
    if table.contains(target:getCardIds("h"), card) then
      room:askToUseRealCard(target, {
        pattern = { card },
        skill_name = zhongchun.name,
        prompt = "#zhongchun-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
        }
      })
    end
  end,
})

return zhongchun
