-- General: 乐周瑜 (tj192__lezhouyu) / Skill: 顾音
-- original
local guyin = fk.CreateSkill {
  name = "tj192__guyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj192__guyin"] = "顾音",
  [":tj192__guyin"] = "锁定技，你没有初始手牌，其他角色的初始手牌+1。其他角色的初始手牌被使用或弃置进入弃牌堆后，你摸一张牌。",
  ["@@tj192__guyin"] = "顾音",
}

local MARK = "@@tj192__guyin"

-- no initial hand for the owner, +1 for everyone else
guyin:addEffect(fk.DrawInitialCards, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(guyin.name)
  end,
  on_refresh = function(self, event, target, player, data)
    if target == player then
      data.num = 0
    elseif not target:hasSkill(guyin.name) then
      data.num = data.num + 1
    end
  end,
})

-- remember which cards are initial hand cards of other players
guyin:addEffect(fk.AfterDrawInitialCards, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(guyin.name, true) and target ~= player and data.cards and #data.cards > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(data.cards) do
      room:setCardMark(Fk:getCardById(id), MARK, 1)
    end
  end,
})

---@param data MoveCardsData[]
local function guyinCards(room, data)
  local ids = {}
  for _, move in ipairs(data) do
    if move.toArea == Card.DiscardPile and
      (move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonDiscard) then
      for _, info in ipairs(move.moveInfo) do
        if Fk:getCardById(info.cardId):getMark(MARK) > 0 then
          table.insertIfNeed(ids, info.cardId)
        end
      end
    end
  end
  return ids
end

guyin:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guyin.name) and #guyinCards(player.room, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { cards = guyinCards(player.room, data) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local n = #event:getCostData(self).cards
    player:drawCards(n, guyin.name)
  end,

  -- a card that reached the discard pile is no longer an "initial hand card"
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    if player.seat ~= 1 then return false end
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId):getMark(MARK) > 0 then
            return true
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          local card = Fk:getCardById(info.cardId)
          if card:getMark(MARK) > 0 then
            room:setCardMark(card, MARK, 0)
          end
        end
      end
    end
  end,
})

return guyin
