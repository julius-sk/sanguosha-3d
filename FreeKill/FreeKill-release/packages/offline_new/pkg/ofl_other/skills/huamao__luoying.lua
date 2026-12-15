local luoying = fk.CreateSkill {
  name = "huamao__luoying",
  dynamic_desc = function (self, player, lang)
    if player:getTableMark("huamao_suit")[self.name] then
      return self.name.."_inner:"..player:getTableMark("huamao_suit")[self.name]
    end
  end,
}

Fk:loadTranslationTable{
  ["huamao__luoying"] = "落英",
  [":huamao__luoying"] = "当其他角色的♣牌因弃置或判定进入弃牌堆后，你可以获得之。",

  [":huamao__luoying_inner"] = "当其他角色的{1}牌因弃置或判定进入弃牌堆后，你可以获得之。",
}

luoying:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(luoying.name) then
      local ids = {}
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          if move.moveReason == fk.ReasonDiscard and move.from and move.from ~= player then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                info.beforeCard:getSuitString(true) == (player:getTableMark("huamao_suit")[luoying.name] or "log_club") then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          elseif move.moveReason == fk.ReasonJudge then
            local judge_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Judge)
            if judge_event and judge_event.data.who ~= player then
              for _, info in ipairs(move.moveInfo) do
                if info.fromArea == Card.Processing and
                  info.beforeCard:getSuitString(true) == (player:getTableMark("huamao_suit")[luoying.name] or "log_club") then
                  table.insertIfNeed(ids, info.cardId)
                end
              end
            end
          end
        end
      end
      ids = table.filter(ids, function (id)
        return table.contains(player.room.discard_pile, id)
      end)
      ids = player.room.logic:moveCardsHoldingAreaCheck(ids)
      if #ids > 0 then
        event:setCostData(self, { cards = ids })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = event:getCostData(self).cards or {}
    if #ids > 1 then
      local cards, _ = room:askToChooseCardsAndChoice(player, {
        cards = ids,
        min_num = 1,
        max_num = #ids,
        skill_name = luoying.name,
        prompt = "#luoying-choose",
        cancel_choices = { "get_all" },
      })
      if #cards > 0 then
        ids = cards
      end
    end
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, luoying.name, nil, true, player, "@@luoying-inhand")
  end,
})

return luoying