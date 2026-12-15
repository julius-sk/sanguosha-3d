-- General: 武陆逊 (tj197__wuluxun)
-- Skill: 雄幕 (tj197__xiongmu)
-- adapted from tenyear/pkg/tenyear_sp/skills/xiongmu.lua

local xiongmu = fk.CreateSkill{
  name = "tj197__xiongmu",
}

Fk:loadTranslationTable{
  ["tj197__xiongmu"] = "雄幕",
  [":tj197__xiongmu"] = "每轮开始时，你可以弃置任意张牌并摸等量的牌（以此法获得的牌本轮不计入你的手牌上限且点数视为8）。当你每回合第一次受到伤害时，你可以打出一张点数为8的牌并令此伤害-1。",

  ["#tj197__xiongmu-discard"] = "雄幕：你可以弃置任意张牌并摸等量的牌（本轮不计入手牌上限且点数视为8）",
  ["#tj197__xiongmu-response"] = "雄幕：你可以打出一张点数为8的牌，令此伤害-1",
  ["@@tj197__xiongmu-inhand-round"] = "雄幕",
}

local card_mark = "@@tj197__xiongmu-inhand-round"

xiongmu:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiongmu.name) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = xiongmu.name,
      prompt = "#tj197__xiongmu-discard",
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    room:throwCard(cards, xiongmu.name, player, player)
    if player.dead then return end
    local ids = player:drawCards(#cards, xiongmu.name, "top", card_mark)
    -- make sure the "number counts as 8" filter is applied right away
    for _, id in ipairs(ids) do
      if table.contains(player:getCardIds("h"), id) then
        room:filterCard(id, player)
      end
    end
  end,
})

xiongmu:addEffect("filter", {
  card_filter = function(self, card, player, isJudgeEvent)
    return card:getMark(card_mark) > 0 and card.number ~= 8 and
      table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(card.name, card.suit, 8)
  end,
})

xiongmu:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark(card_mark) > 0
  end,
})

xiongmu:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiongmu.name) and
      player:getMark("tj197__xiongmu_damaged-turn") == 0 and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.to == player
      end, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    -- only the first damage of the turn is eligible, whether or not a card is played
    room:setPlayerMark(player, "tj197__xiongmu_damaged-turn", 1)
    local respond = room:askToResponse(player, {
      skill_name = xiongmu.name,
      pattern = ".|8",
      prompt = "#tj197__xiongmu-response",
      cancelable = true,
    })
    if respond then
      event:setCostData(self, { extra_data = respond })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:responseCard(event:getCostData(self).extra_data)
    data:changeDamage(-1)
  end,
})

-- AI：每轮开始把不关键的手牌（桃/闪/酒/无懈以外）换成点数为8的牌；打出8点牌减伤走引擎默认
local xiongmu_keep = { peach = true, jink = true, analeptic = true, nullification = true }
xiongmu:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local ids = table.filter(ai:getEnabledCards(), function(id)
      local c = Fk:getCardById(id)
      return table.contains(ai.player:getCardIds("h"), id) and not xiongmu_keep[c.trueName] and c.number ~= 8
    end)
    return ids, #ids
  end,
})

return xiongmu
