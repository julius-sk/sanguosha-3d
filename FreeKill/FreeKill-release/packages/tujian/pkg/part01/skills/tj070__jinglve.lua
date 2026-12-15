-- General: tj070__mousimashi (谋司马师)  Skill: tj070__jinglve (景略)
-- original
local jinglve = fk.CreateSkill {
  name = "tj070__jinglve",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj070__jinglve"] = "景略",
  [":tj070__jinglve"] = "锁定技，你于你的回合内获得的牌标记为“死士”牌，当你使用“死士”牌时：若你的手牌数为质数，此牌不能被响应；当你的手牌数为完全平方数时，此牌伤害回复值+1；当你的手牌数等于你失去的体力值时，“死士”牌可以额外结算一次。",

  ["@@tj070__sishi-inhand"] = "死士",
  ["#tj070__jinglve-extra"] = "景略：是否令%arg额外结算一次？",
}

local function isPrime(n)
  if n < 2 then return false end
  for i = 2, math.floor(math.sqrt(n)) do
    if n % i == 0 then return false end
  end
  return true
end

local function isSquare(n)
  local r = math.floor(math.sqrt(n) + 0.5)
  return r * r == n
end

-- cards obtained during your own turn become "sishi" cards
jinglve:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not player:hasSkill(jinglve.name) or player.room.current ~= player then return false end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        return true
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            room:setCardMark(Fk:getCardById(info.cardId), "@@tj070__sishi-inhand", 1)
          end
        end
      end
    end
  end,
})

jinglve:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jinglve.name) and data:hasMark("@@tj070__sishi-inhand") then
      local n = player:getHandcardNum()
      return isPrime(n) or isSquare(n) or n == player:getLostHp()
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- hand size is read once, after the used card has left the hand
    local n = player:getHandcardNum()
    if isPrime(n) then
      data.disresponsiveList = table.simpleClone(room.players)
    end
    if isSquare(n) then
      data.additionalDamage = (data.additionalDamage or 0) + 1
      data.additionalRecover = (data.additionalRecover or 0) + 1
    end
    if n == player:getLostHp() and (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      room:askToSkillInvoke(player, {
        skill_name = jinglve.name,
        prompt = "#tj070__jinglve-extra:::"..data.card:toLogString(),
      }) then
      data.additionalEffect = (data.additionalEffect or 0) + 1
    end
  end,
})

-- AI：“死士”牌额外结算一次总是要（自己用的牌，多结算一次对己方有利）。
jinglve:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return jinglve
