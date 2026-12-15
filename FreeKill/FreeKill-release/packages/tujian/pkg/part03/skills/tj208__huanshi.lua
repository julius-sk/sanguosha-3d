-- General: tj208__mouzhugejin (谋诸葛瑾)  Skill: 缓释
-- adapted from mobile/pkg/mobile_mougong/skills/huanshi.lua (FreeKill community package, GPL-3.0)


local huanshi = fk.CreateSkill({
  name = "tj208__huanshi",
})

Fk:loadTranslationTable{
  ["tj208__huanshi"] = "缓释",
  [":tj208__huanshi"] = "当一名角色的判定牌生效前，你可以观看牌堆顶的X张牌（X为你的体力值)，然后可以用这些牌或手牌中的一张替换判定牌。",

  ["#tj208__huanshi-invoke"] = "缓释：是否观看牌堆顶的%arg张牌，然后可以替换 %dest 的“%arg2”判定？",
  ["#tj208__huanshi-ask"] = "缓释：你可以用手牌或牌堆顶的牌替换 %dest 的“%arg”判定%arg2",

}

huanshi:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huanshi.name)
  end,
  on_cost = function(self, event, target, player, data)
    -- 牌面写「可以观看」，所以先问一次；X 为体力值（至少看 1 张才有意义）
    if player.hp < 1 and player:isKongcheng() then return false end
    if player.room:askToSkillInvoke(player, {
      skill_name = huanshi.name,
      prompt = "#tj208__huanshi-invoke::" .. target.id .. ":" .. math.max(player.hp, 0) .. ":" .. data.reason,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = player.hp > 0 and room:getNCards(player.hp) or {}
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = huanshi.name,
      pattern = ".",
      prompt = "#tj208__huanshi-ask::" .. target.id .. ":" .. data.reason .. ":" .. data.card:toLogString(),
      expand_pile = card,
    })
    if #cards == 0 then return end
    if table.contains(card, cards[1]) then
      local newId = cards[1]
      local oldId = data.card:getEffectiveId()
      card = Fk:getCardById(newId)
      room:moveCardTo(cards, Card.Processing, nil, fk.ReasonJustMove, huanshi.name, nil, true, player)
      data.card = card
      room:sendLog{
        type = "#ChangedJudge",
        from = player.id,
        to = { data.who.id },
        arg2 = card,
        arg = huanshi.name,
      }
      data.card = room:filterCard(newId, data.who, true)
      room:moveCards{
        ids = { oldId },
        toArea = Card.DrawPile,
        moveReason = fk.ReasonJudge,
        skillName = huanshi.name,
        drawPilePosition = 1,
      }
    else
      room:changeJudge{
        card = Fk:getCardById(cards[1]),
        player = player,
        data = data,
        skillName = huanshi.name,
        response = false,
        exchange = true,
      }
    end
  end,
})

-- AI：判定者是友方就要判定“成立”，敌方就要“不成立”（闪电反过来）。结果已如意、或判定条件是“任意牌”时不发动。
--     替换用的牌优先从牌堆顶的牌里挑（不花自己的牌），其次挑最不值钱的手牌。
local function judgeGood(judge, card)
  local function good(res)
    return res == "good" or (type(res) == "table" and table.contains(res, "good"))
  end
  for pattern, res in pairs(judge.pattern) do
    if pattern ~= "else" and card:matchPattern(pattern) then return good(res) end
  end
  return good(judge.pattern["else"])
end
local function huanshiJudge(ai)
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Judge, true)
  local judge = e and e.data
  if not (judge and judge.who and judge.card and type(judge.pattern) == "table") then return nil end
  if judge.pattern["."] then return nil end
  local want = ai:isFriend(judge.who)
  if judge.reason == "lightning" then want = not want end
  return judge, want
end

huanshi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local judge, want = huanshiJudge(ai)
    return judge ~= nil and judgeGood(judge, judge.card) ~= want
  end,
})
huanshi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local judge, want = huanshiJudge(ai)
    if not judge or judgeGood(judge, judge.card) == want then return {}, 0 end
    local hand = ai.player:getCardIds("h")
    local best, best_cost
    for _, id in ipairs(ai:getEnabledCards()) do
      if judgeGood(judge, Fk:getCardById(id)) == want then
        local cost = table.contains(hand, id) and ai:getCardValue(id, "keep_value") + 1 or 0
        if not best_cost or cost < best_cost then best, best_cost = id, cost end
      end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return huanshi
