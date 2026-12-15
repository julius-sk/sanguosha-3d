-- General: 谋司马懿 (tj003__mousimayi)
-- Skill: 鬼才 (tj003__guicai)
-- adapted from standard_ex/pkg/general/skills/guicai.lua

local guicai = fk.CreateSkill{
  name = "tj003__guicai",
}

Fk:loadTranslationTable{
  ["tj003__guicai"] = "鬼才",
  [":tj003__guicai"] = "当一名角色的判定牌生效前，你可以打出一张牌代替之，然后若此牌为：♥，你回复1点体力；♣，你摸两张牌。",

  ["#tj003__guicai-ask"] = "鬼才：你可以打出一张牌代替 %dest 的 %arg 判定",
}

guicai:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guicai.name) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(table.connect(player:getHandlyIds(), player:getCardIds("e")), function (id)
      return not player:prohibitResponse(Fk:getCardById(id))
    end)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      skill_name = guicai.name,
      include_equip = true,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj003__guicai-ask::"..target.id..":"..data.reason,
      expand_pile = player:getHandlyIds(false),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:getCardById(event:getCostData(self).cards[1])
    local suit = card.suit
    room:changeJudge{
      card = card,
      player = player,
      data = data,
      skillName = guicai.name,
      response = true,
    }
    if player.dead then return end
    if suit == Card.Heart then
      if player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = guicai.name,
        }
      end
    elseif suit == Card.Club then
      player:drawCards(2, guicai.name)
    end
  end,
})

-- 判定牌是否命中 pattern 里的 "good"（命中=判定条件成立；闪电成立对判定者是坏事）
local function hasGood(res)
  return res == "good" or (type(res) == "table" and table.contains(res, "good"))
end
local function judgeGood(judge, card)
  for pattern, res in pairs(judge.pattern) do
    if pattern ~= "else" and card:matchPattern(pattern) then return hasGood(res) end
  end
  return hasGood(judge.pattern["else"])
end

-- 改判：判定者是友方就要“成立”，敌方就要“不成立”（闪电反过来）。
-- 结果已如意时，只在能顺手打出♣（摸两张）或受伤时打出♥（回血）且不改变结果时才打。
guicai:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local judge = ai.room.logic:getCurrentEvent().data
    if not (judge and judge.who and judge.pattern and judge.card) then return {}, 0 end
    local want = ai:isFriend(judge.who)
    if judge.reason == "lightning" then want = not want end
    local player = ai.player
    local function bonus(c)
      if c.suit == Card.Club then return 2 end
      if c.suit == Card.Heart and player:isWounded() then return 3 end
      return 0
    end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local fixed = judgeGood(judge, judge.card) == want
    local best, best_v = nil, -1
    for _, id in ipairs(cards) do
      local c = Fk:getCardById(id)
      if judgeGood(judge, c) == want then
        local v = bonus(c)
        if (not fixed or v > 0) and v > best_v then best, best_v = id, v end
      end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return guicai
