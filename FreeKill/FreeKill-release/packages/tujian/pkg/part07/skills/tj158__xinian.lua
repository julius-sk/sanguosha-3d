-- General: 严颜 (tj158__yanyan) / Skill: 夕年
-- original
local xinian = fk.CreateSkill {
  name = "tj158__xinian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj158__xinian"] = "夕年",
  [":tj158__xinian"] = "锁定技，当你不因此法获得红色牌时你摸一张牌，你的红色牌不计入你的手牌上限，你使用红色牌造成的伤害改为X（X为此牌在你手牌中的轮数）。当你处于其他角色的攻击范围内时，其使用【杀】不能指定手牌数小于你的其他角色为目标。",
}

local ROUND_MARK = "tj158__xinian_round-inhand"

---@param data MoveCardsData[]
local function gotRed(player, data)
  for _, move in ipairs(data) do
    if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= xinian.name then
      for _, info in ipairs(move.moveInfo) do
        if Fk:getCardById(info.cardId).color == Card.Red then
          return true
        end
      end
    end
  end
  return false
end

xinian:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xinian.name) and gotRed(player, data)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, xinian.name)
  end,

  -- remember the round in which each card entered the hand
  can_refresh = function(self, event, target, player, data)
    if not player:hasSkill(xinian.name, true) then return false end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        return true
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local round = room:getBanner("RoundCount") or 1
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            room:setCardMark(Fk:getCardById(info.cardId), ROUND_MARK, round)
          end
        end
      end
    end
  end,
})

xinian:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return player:hasSkill(xinian.name) and card.color == Card.Red
  end,
})

-- compute X before the card leaves the hand
xinian:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(xinian.name) and data.card.color == Card.Red
  end,
  on_refresh = function(self, event, target, player, data)
    local round = player.room:getBanner("RoundCount") or 1
    local hand = player:getCardIds("h")
    local x
    for _, id in ipairs(Card:getIdList(data.card)) do
      if table.contains(hand, id) then
        local since = Fk:getCardById(id):getMark(ROUND_MARK)
        if since == 0 then since = round end
        x = math.max(x or 0, round - since + 1)
      end
    end
    if x then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj158__xinian = x
    end
  end,
})

xinian:addEffect(fk.DetermineDamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(xinian.name) and data.card then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if e then
        local use = e.data
        return use.card == data.card and use.from == player and use.extra_data and
          use.extra_data.tj158__xinian and use.extra_data.tj158__xinian ~= data.damage
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    local x = e.data.extra_data.tj158__xinian
    data:changeDamage(x - data.damage)
  end,
})

xinian:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    if from and to and card and card.trueName == "slash" then
      return table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= from and p ~= to and p:hasSkill(xinian.name) and from:inMyAttackRange(p) and
          to:getHandcardNum() < p:getHandcardNum()
      end) ~= nil
    end
  end,
})

return xinian
