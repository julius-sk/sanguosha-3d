
local renfang = fk.CreateSkill{
  name = "os__renfang",
  tags = { Skill.Compulsory },
  derived_piles = "os__renfang",
}

Fk:loadTranslationTable{
  ["os__renfang"] = "人方",
  [":os__renfang"] = "锁定技，当一张你使用或打出的牌移至弃牌堆后，你将之置为“人方”。"..
  "每有一张“人方”，你的手牌上限+1；每有五张“人方”，你使用【杀】次数+1。",
}

renfang:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(renfang.name) then
      local room = player.room
      local cards = {}
      for _, move in ipairs(data) do
        if move.from == nil and (move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonResponse) then
          local move_event = room.logic:getCurrentEvent()
          local use_event = move_event.parent
          if use_event ~= nil and (use_event.event == GameEvent.UseCard or use_event.event == GameEvent.RespondCard) then
            local use = use_event.data
            if use.from == player then
              local card_ids = room:getSubcardsByRule(use.card)
              for _, info in ipairs(move.moveInfo) do
                if table.contains(card_ids, info.cardId) and
                  table.contains(room.discard_pile, info.cardId) then
                  table.insertIfNeed(cards, info.cardId)
                end
              end
            end
          end
        end
      end
      cards = room.logic:moveCardsHoldingAreaCheck(cards)
      if #cards > 0 then
        event:setCostData(self, { cards = cards })
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player:addToPile(renfang.name, event:getCostData(self).cards, true, renfang.name, player)
  end,
})

renfang:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(renfang.name) then
      return #player:getPile(renfang.name)
    end
  end,
})

renfang:addEffect("targetmod", {
  residue_func = function (self, player, skill, scope, card, to)
    if player:hasSkill(renfang.name) and card and card.trueName == "slash" then
      return #player:getPile(renfang.name) // 5
    end
  end,
})

return renfang
