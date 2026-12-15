-- General: tj273__lediaochan (乐貂蝉)  Skill: tj273__tanban (檀板)
-- adapted from tenyear/pkg/tenyear_huicui/skills/tanban.lua (GPL-3.0)
local tanban = fk.CreateSkill {
  name = "tj273__tanban",
}

Fk:loadTranslationTable{
  ["tj273__tanban"] = "檀板",
  [":tj273__tanban"] = "游戏开始和摸牌阶段结束时，你可以将任意张手牌增加或去除“檀板”标记，“檀板”牌不计入你的手牌上限。（你的“檀板”牌数至多为5）",

  ["@@tj273__tanban-inhand"] = "檀板",
  ["#tj273__tanban-invoke"] = "檀板：选择至多5张手牌作为“檀板”牌（未选择的手牌将去除“檀板”标记）",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    -- the player picks the final set of marked cards (at most 5); this covers any add/remove combination
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 5,
      include_equip = false,
      skill_name = tanban.name,
      prompt = "#tj273__tanban-invoke",
      cancelable = true,
    })
    if cards and #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    for _, id in ipairs(player:getCardIds("h")) do
      local want = table.contains(cards, id) and 1 or 0
      if Fk:getCardById(id):getMark("@@tj273__tanban-inhand") ~= want then
        room:setCardMark(Fk:getCardById(id), "@@tj273__tanban-inhand", want)
      end
    end
  end,
}

tanban:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tanban.name) and not player:isKongcheng()
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tanban:addEffect(fk.EventPhaseEnd, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tanban.name) and player.phase == Player.Draw and
      not player:isKongcheng()
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tanban:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return player:hasSkill(tanban.name) and card:getMark("@@tj273__tanban-inhand") > 0
  end,
})

tanban:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, id in ipairs(player:getCardIds("h")) do
    room:setCardMark(Fk:getCardById(id), "@@tj273__tanban-inhand", 0)
  end
end)

-- AI：留一张最好用的即时牌不标（给“低讴”视为使用），其余手牌标为“檀板”，至多 5 张；只有一张手牌就标它。
local best_unmarked = { ex_nihilo = 6, peach = 5, duel = 4, slash = 3, snatch = 2, dismantlement = 2 }
tanban:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards <= 1 then return cards, 1 end
    local keep, keep_v = nil, 0
    for _, id in ipairs(cards) do
      local v = best_unmarked[Fk:getCardById(id).trueName] or 0
      if v > keep_v then keep, keep_v = id, v end
    end
    keep = keep or cards[1]
    local pick = {}
    for _, id in ipairs(cards) do
      if id ~= keep and #pick < 5 then table.insert(pick, id) end
    end
    return pick, 1
  end,
})

return tanban
