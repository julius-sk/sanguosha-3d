
local mingdiao = fk.CreateSkill {
  name = "ofl_evil__mingdiao",
}

Fk:loadTranslationTable{
  ["ofl_evil__mingdiao"] = "冥凋",
  [":ofl_evil__mingdiao"] = "其他角色的牌因弃置而进入弃牌堆时，你可以获得之。",

  ["#ofl_evil__mingdiao-choose"] = "冥凋：选择要获得的牌",
}

mingdiao:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(mingdiao.name) then
      local ids = {}
      for _, move in ipairs(data) do
        if move.from and move.from ~= player and move.moveReason == fk.ReasonDiscard and
          move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              table.insertIfNeed(ids, info.cardId)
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
    local ids = table.simpleClone(event:getCostData(self).cards or {})
    if #ids > 1 then
      local cards, _ = room:askToChooseCardsAndChoice(player, {
        cards = ids,
        min_num = 1,
        max_num = #ids,
        skill_name = mingdiao.name,
        prompt = "#ofl_evil__mingdiao-choose",
        cancel_choices = { "get_all" },
      })
      if #cards > 0 then
        ids = cards
      end
    end
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, mingdiao.name, nil, true, player)
  end,
})

mingdiao:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return mingdiao