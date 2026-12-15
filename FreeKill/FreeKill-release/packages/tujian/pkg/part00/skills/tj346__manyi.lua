-- General: 孟优 (tj346__mengyou)
-- Skill: 蛮裔 (tj346__manyi)
-- original
local tj346__manyi = fk.CreateSkill {
  name = "tj346__manyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj346__manyi"] = "蛮裔",
  [":tj346__manyi"] = "锁定技，【南蛮入侵】被响应时，你摸一张牌。【南蛮入侵】被弃置时，你获得之。",
}

-- a card is played (or a nullification is used) in response to Savage Assault
local respond_spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj346__manyi.name) and data.responseToEvent and
      data.responseToEvent.card and data.responseToEvent.card.trueName == "savage_assault"
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj346__manyi.name)
  end,
}
tj346__manyi:addEffect(fk.CardResponding, respond_spec)
tj346__manyi:addEffect(fk.CardUsing, respond_spec)

local function getDiscardedSavage(room, data)
  local ids = {}
  for _, move in ipairs(data) do
    if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
      for _, info in ipairs(move.moveInfo) do
        if Fk:getCardById(info.cardId).trueName == "savage_assault" and
          table.contains(room.discard_pile, info.cardId) then
          table.insertIfNeed(ids, info.cardId)
        end
      end
    end
  end
  return ids
end

tj346__manyi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj346__manyi.name) and #getDiscardedSavage(player.room, data) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = getDiscardedSavage(room, data)
    if #ids > 0 then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, tj346__manyi.name)
    end
  end,
})

return tj346__manyi
