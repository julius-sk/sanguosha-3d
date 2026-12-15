
local jiang = fk.CreateSkill {
  name = "wzzz__jiang",
}

Fk:loadTranslationTable {
  ["wzzz__jiang"] = "激昂",
  [":wzzz__jiang"] = "当你使用【决斗】或红色【杀】指定目标后，或成为【决斗】或红色【杀】的目标后，你可以摸一张牌。"..
  "【决斗】或红色【杀】因弃置进入弃牌堆后，你可以失去1点体力获得之（每回合限一次）。",

  ["#wzzz__jiang-draw"] = "激昂：你可以摸一张牌",
  ["#wzzz__jiang-prey"] = "激昂：你可以失去1点体力，获得弃置的【决斗】和红色【杀】",

  ["$wzzz__jiang1"] = "策虽暗稚，窃有微志。",
  ["$wzzz__jiang2"] = "收合流散，东据吴会。",
}

jiang:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(jiang.name) and data.firstTarget and
      ((data.card.trueName == "slash" and data.card.color == Card.Red) or data.card.name == "duel")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiang.name,
      prompt = "#wzzz__jiang-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jiang.name)
  end,
})

jiang:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(jiang.name) and
      ((data.card.trueName == "slash" and data.card.color == Card.Red) or data.card.name == "duel")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiang.name,
      prompt = "#wzzz__jiang-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jiang.name)
  end,
})

jiang:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(jiang.name) and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
      local cards = {}
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            local card = Fk:getCardById(info.cardId)
            if ((card.trueName == "slash" and card.color == Card.Red) or card.name == "duel") and
              table.contains(player.room.discard_pile, info.cardId) then
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end
      if #cards > 0 then
        event:setCostData(self, {cards = cards})
        return true
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiang.name,
      prompt = "#wzzz__jiang-prey",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    room:loseHp(player, 1, jiang.name)
    if player.dead then return end
    cards = table.filter(cards, function (id)
      return room:getCardArea(id) == Card.DiscardPile
    end)
    if #cards > 0 then
      room:moveCardTo(cards, Player.Hand, player, fk.ReasonJustMove, jiang.name, nil, true, player)
    end
  end,
})

return jiang