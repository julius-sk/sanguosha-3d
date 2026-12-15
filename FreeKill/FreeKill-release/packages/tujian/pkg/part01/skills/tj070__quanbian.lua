-- General: tj070__mousimashi (谋司马师)  Skill: tj070__quanbian (权变)
-- original
local quanbian = fk.CreateSkill {
  name = "tj070__quanbian",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj070__quanbian"] = "权变",
  [":tj070__quanbian"] = "限定技，准备阶段，你可以从牌堆顶亮出牌直到出现重复的点数，你获得这些牌。此技能发动后，你声明一个点数，当你使用过该点数的所有花色牌时，你可以重置此技能。",

  ["#tj070__quanbian-invoke"] = "权变：你可以从牌堆顶亮出牌直到出现重复的点数，然后获得这些牌",
  ["#tj070__quanbian-number"] = "权变：声明一个点数，使用过该点数四种花色的牌后可以重置此技能",
  ["#tj070__quanbian-reset"] = "权变：是否重置“权变”？",
  ["@tj070__quanbian"] = "权变",
  ["#tj070__quanbian_declare"] = "%from 声明的点数为 %arg",
}

local numberStr = {"A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"}
local suitStr = {
  [Card.Spade] = "♠", [Card.Heart] = "♥", [Card.Club] = "♣", [Card.Diamond] = "♦",
}

local function updateMark(room, player)
  local num = player:getMark("tj070__quanbian_number")
  if num == 0 then
    room:setPlayerMark(player, "@tj070__quanbian", 0)
    return
  end
  local str = numberStr[num]
  for _, suit in ipairs(player:getTableMark("tj070__quanbian_suits")) do
    str = str .. (suitStr[suit] or "")
  end
  room:setPlayerMark(player, "@tj070__quanbian", str)
end

quanbian:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(quanbian.name) and player.phase == Player.Start and
      player:usedSkillTimes(quanbian.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = quanbian.name,
      prompt = "#tj070__quanbian-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards, seen = {}, {}
    -- hard cap of 14 cards: with 13 numbers a repeat must have appeared by then
    for _ = 1, 14 do
      local ids = room:getNCards(1)
      if #ids == 0 then break end
      local id = ids[1]
      room:moveCardTo(id, Card.Processing, nil, fk.ReasonJustMove, quanbian.name, nil, true, player)
      table.insert(cards, id)
      local num = Fk:getCardById(id).number
      if seen[num] then break end
      seen[num] = true
      room:delay(300)
    end
    cards = table.filter(cards, function(id)
      return room:getCardArea(id) == Card.Processing
    end)
    if #cards > 0 then
      if player.dead then
        room:cleanProcessingArea(cards, quanbian.name)
        return
      end
      room:obtainCard(player, cards, true, fk.ReasonJustMove, player, quanbian.name)
    end
    if player.dead then return end
    local choice = room:askToChoice(player, {
      choices = numberStr,
      skill_name = quanbian.name,
      prompt = "#tj070__quanbian-number",
    })
    local num = table.indexOf(numberStr, choice)
    if num < 1 then num = 1 end
    room:setPlayerMark(player, "tj070__quanbian_number", num)
    room:setPlayerMark(player, "tj070__quanbian_suits", 0)
    updateMark(room, player)
    room:sendLog{
      type = "#tj070__quanbian_declare",
      from = player.id,
      arg = numberStr[num],
      toast = true,
    }
  end,
})

-- track the suits of used cards with the declared number; offer the reset once all four are used
quanbian:addEffect(fk.CardUsing, {
  anim_type = "special",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(quanbian.name, true) then return false end
    local num = player:getMark("tj070__quanbian_number")
    if num == 0 or data.card.number ~= num or suitStr[data.card.suit] == nil then return false end
    return #player:getTableMark("tj070__quanbian_suits") >= 4 and
      player:usedSkillTimes(quanbian.name, Player.HistoryGame) > 0
  end,
  -- fix 2026-12-14：花色记录从 can_trigger 移到 refresh（refresh 在同一事件的 trigger 之前执行）
  can_refresh = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(quanbian.name, true) then return false end
    local num = player:getMark("tj070__quanbian_number")
    return num ~= 0 and data.card.number == num and suitStr[data.card.suit] ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if room:addTableMarkIfNeed(player, "tj070__quanbian_suits", data.card.suit) then
      updateMark(room, player)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    -- the declaration is consumed whether or not the player takes the reset
    room:setPlayerMark(player, "tj070__quanbian_number", 0)
    room:setPlayerMark(player, "tj070__quanbian_suits", 0)
    updateMark(room, player)
    return room:askToSkillInvoke(player, {
      skill_name = quanbian.name,
      prompt = "#tj070__quanbian-reset",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:setSkillUseHistory(quanbian.name, 0, Player.HistoryGame)
  end,
})

quanbian:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "tj070__quanbian_number", 0)
  room:setPlayerMark(player, "tj070__quanbian_suits", 0)
  room:setPlayerMark(player, "@tj070__quanbian", 0)
end)

-- AI：准备阶段总是亮牌拿牌，能重置就重置。声明点数时选手里花色种类最多的点数（最容易凑齐四种花色）。
quanbian:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
quanbian:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local best, best_n = choices[1], -1
    for _, c in ipairs(choices) do
      local num = table.indexOf(numberStr, c)
      if num > 0 then
        local suits = {}
        for _, id in ipairs(ai.player:getCardIds("h")) do
          local card = Fk:getCardById(id)
          if card.number == num then suits[card.suit] = true end
        end
        local n = 0
        for _ in pairs(suits) do n = n + 1 end
        if n > best_n then best, best_n = c, n end
      end
    end
    return { best }, 1
  end,
})

return quanbian
