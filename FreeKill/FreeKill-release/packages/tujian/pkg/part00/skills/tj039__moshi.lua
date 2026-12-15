-- General: 魏蔡文姬 (tj039__weicaiwenji)
-- Skill: 默识 (tj039__moshi)
-- adapted from sp/pkg/sp/skills/mozhi.lua (GPL-3.0)
local moshi = fk.CreateSkill {
  name = "tj039__moshi",
}

Fk:loadTranslationTable {
  ["tj039__moshi"] = "默识",
  [":tj039__moshi"] = "结束阶段，你可以将一张手牌当你本回合出牌阶段使用过的一张即时牌使用，然后你可以将一张手牌当你本回合出牌阶段使用过的另一张即时牌使用。",

  ["#tj039__moshi-invoke"] = "默识：你可以将一张手牌当你本回合出牌阶段使用过的一张即时牌使用",
}

-- names of the basic / normal trick cards you used in your play phase(s) this turn (one entry per use)
local function getMoshiNames(player)
  local room = player.room
  local names = {}
  local phase_ids = {}
  room.logic:getEventsOfScope(GameEvent.Phase, 999, function(e)
    if e.data.phase == Player.Play then
      table.insert(phase_ids, { e.id, e.end_id })
    end
  end, Player.HistoryTurn)
  if #phase_ids == 0 then return names end
  room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
    local in_play = false
    for _, ids in ipairs(phase_ids) do
      if #ids == 2 and e.id > ids[1] and e.id < ids[2] then
        in_play = true
        break
      end
    end
    if in_play then
      local use = e.data
      if use.from == player and (use.card.type == Card.TypeBasic or use.card:isCommonTrick()) then
        table.insert(names, use.card.name)
      end
    end
  end, Player.HistoryTurn)
  return names
end

local function unique(names)
  local ret = {}
  for _, n in ipairs(names) do
    table.insertIfNeed(ret, n)
  end
  return ret
end

local function askMoshi(player, names, skip)
  return player.room:askToUseVirtualCard(player, {
    name = unique(names),
    skill_name = moshi.name,
    prompt = "#tj039__moshi-invoke",
    cancelable = true,
    extra_data = {
      bypass_times = true,
      extraUse = true,
    },
    card_filter = {
      n = 1,
      cards = player:getHandlyIds(),
    },
    skip = skip,
  })
end

moshi:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moshi.name) and player.phase == Player.Finish and
      #player:getHandlyIds() > 0 and #getMoshiNames(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local names = getMoshiNames(player)
    local use = askMoshi(player, names, true)
    if use then
      event:setCostData(self, {choice = names, extra_data = use})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local names = event:getCostData(self).choice
    local use = event:getCostData(self).extra_data
    -- "another" card: drop one use of the chosen name from the list
    table.removeOne(names, use.card.name)
    room:useCard(use)
    if player.dead or #player:getHandlyIds() == 0 or #names == 0 then return end
    askMoshi(player, names, false)
  end,
})

-- AI：askToUseVirtualCard（virtual_viewas，多牌名）不走面板，手算：最不值钱的两张手牌 × 可选牌名 × 目标，
-- 用推演收益挑最好的，返回 { 子牌, 目标, 牌名 }（目标为空时引擎用默认目标）。
moshi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player, extra = ai.player, ai.data[4] or {}
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      for _, name in ipairs(extra.choices or {}) do
        local card = Fk:cloneCard(name)
        card:addSubcard(id)
        card.skillName = self.skill_name
        local options = {}
        local n = card:getSkill(player):getMinTargetNum(player)
        if n == 0 then
          options = { {} }
        elseif n == 1 then
          for _, p in ipairs(card:getAvailableTargets(player, extra)) do table.insert(options, { p }) end
        end
        for _, tos in ipairs(options) do
          local sim = #tos > 0 and tos or card:getDefaultTarget(player, extra)
          if #sim > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = sim, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best, best_val = { { id }, tos, name }, v end
          end
        end
      end
    end
    return best, best_val
  end,
})

return moshi
