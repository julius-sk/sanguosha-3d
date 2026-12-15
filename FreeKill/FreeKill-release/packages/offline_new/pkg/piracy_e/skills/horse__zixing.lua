local zixing = fk.CreateSkill {
  name = "horse__zixing",
}

Fk:loadTranslationTable{
  ["horse__zixing"] = "资馨",
  [":horse__zixing"] = "当你于回合外获得牌后，你可以使用其中一张牌。",

  ["#horse__zixing-use"] = "资馨：你可以使用其中一张牌",
}

zixing:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zixing.name) and player.room:getCurrent() ~= player then
      for _, move in ipairs(data) do
        if move.toArea == Card.PlayerHand then
          if move.to == player and move.toArea == Card.PlayerHand then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(player:getCardIds("h"), info.cardId) then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.PlayerHand then
        if move.to == player and move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end
    end
    local use = room:askToUseRealCard(player, {
      pattern = cards,
      skill_name = zixing.name,
      prompt = "#horse__zixing-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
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

return zixing
