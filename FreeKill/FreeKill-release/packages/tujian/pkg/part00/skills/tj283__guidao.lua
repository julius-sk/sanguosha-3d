-- General: 界张角 (tj283__jiezhangjiao)
-- Skill: 鬼道 (tj283__guidao)
-- adapted from ol/pkg/ol_ex/skills/guidao.lua (GPL-3.0)
local guidao = fk.CreateSkill {
  name = "tj283__guidao",
}

Fk:loadTranslationTable{
  ["tj283__guidao"] = "鬼道",
  [":tj283__guidao"] = "一名角色的判定牌生效前，你可以打出一张黑色牌替换之。若你打出的牌为♠️ 2-9，你摸一张牌。",

  ["#tj283__guidao-ask"] = "鬼道：你可以打出一张黑色牌替换 %dest 的“%arg”判定，若打出♠2~9，你摸一张牌",
}

guidao:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guidao.name) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(table.connect(player:getHandlyIds(), player:getCardIds("e")), function (id)
      return Fk:getCardById(id).color == Card.Black and not player:prohibitResponse(Fk:getCardById(id))
    end)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      skill_name = guidao.name,
      include_equip = true,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj283__guidao-ask::"..target.id..":"..data.reason,
      expand_pile = player:getHandlyIds(false),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local card = Fk:getCardById(event:getCostData(self).cards[1])
    player.room:changeJudge{
      card = card,
      player = player,
      data = data,
      skillName = guidao.name,
      response = true,
      exchange = true,
    }
    if not player.dead and card.suit == Card.Spade and card.number > 1 and card.number < 10 then
      player:drawCards(1, guidao.name)
    end
  end,
})

-- AI：改判（照 part08 鬼才）。判定者是友方要“成立”，敌方要“不成立”（闪电反过来）；
-- 结果已如意时，只在能打出♠2~9（摸一张）且不改变结果时才打。
local function hasGood(res)
  return res == "good" or (type(res) == "table" and table.contains(res, "good"))
end
local function judgeGood(judge, card)
  if type(judge.pattern) ~= "table" then return card:matchPattern(judge.pattern or ".") end
  for pattern, res in pairs(judge.pattern) do
    if pattern ~= "else" and card:matchPattern(pattern) then return hasGood(res) end
  end
  return hasGood(judge.pattern["else"])
end
guidao:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local judge = ai.room.logic:getCurrentEvent().data
    if not (judge and judge.who and judge.pattern and judge.card) then return {}, 0 end
    if judge.reason == "tj283__leibao" then return {}, 0 end -- 雷暴自己的判定结果无所谓
    local want = ai:isFriend(judge.who)
    -- 这些判定“成立”对判定者是坏事
    if table.contains({ "lightning", "leiji", "tj283__leibao_effect" }, judge.reason) then want = not want end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local fixed = judgeGood(judge, judge.card) == want
    for _, id in ipairs(cards) do
      local c = Fk:getCardById(id)
      local bonus = c.suit == Card.Spade and c.number > 1 and c.number < 10
      if judgeGood(judge, c) == want and (not fixed or bonus) then return { id }, 1 end
    end
    return {}, 0
  end,
})

return guidao
