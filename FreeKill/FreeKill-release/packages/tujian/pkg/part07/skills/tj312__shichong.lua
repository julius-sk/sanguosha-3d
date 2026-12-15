-- General: 董白 (tj312__dongbai) / Skill: 恃宠
-- original
local shichong = fk.CreateSkill {
  name = "tj312__shichong",
}

Fk:loadTranslationTable{
  ["tj312__shichong"] = "恃宠",
  [":tj312__shichong"] = "准备阶段或当你受到一点伤害后，你可以展示一张牌并选择一名其他角色，其选择一项：①你弃置其两张牌；②你摸两张牌，然后其获得此牌。",
  ["#tj312__shichong-invoke"] = "恃宠：你可以展示一张牌并选择一名其他角色，其选择：你弃置其两张牌，或你摸两张牌且其获得此牌",
  ["#tj312__shichong-choice"] = "恃宠：%src 展示了%arg，请选择一项",
  ["tj312__shichong_discard"] = "%src弃置你两张牌",
  ["tj312__shichong_draw"] = "%src摸两张牌，然后你获得其展示的牌",
}

local spec = {
  anim_type = "control",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".",
      skill_name = shichong.name,
      prompt = "#tj312__shichong-invoke",
      cancelable = true,
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = event:getCostData(self).cards[1]
    player:showCards({ id })
    if player.dead or to.dead then return end
    local choices = {}
    if not to:isNude() then
      table.insert(choices, "tj312__shichong_discard:" .. player.id)
    end
    table.insert(choices, "tj312__shichong_draw:" .. player.id)
    local choice = room:askToChoice(to, {
      choices = choices,
      skill_name = shichong.name,
      prompt = "#tj312__shichong-choice:" .. player.id .. "::" .. Fk:getCardById(id):toLogString(),
    })
    if choice and choice:startsWith("tj312__shichong_discard") then
      local n = math.min(2, #to:getCardIds("he"))
      if n > 0 then
        local ids = room:askToChooseCards(player, {
          target = to,
          min = n,
          max = n,
          flag = "he",
          skill_name = shichong.name,
        })
        if #ids > 0 then
          room:throwCard(ids, shichong.name, to, player)
        end
      end
    else
      player:drawCards(2, shichong.name)
      if not to.dead and room:getCardOwner(id) == player and
        table.contains(player:getCardIds("he"), id) then
        room:obtainCard(to, id, true, fk.ReasonPrey, to, shichong.name)
      end
    end
  end,
}

shichong:addEffect(fk.EventPhaseStart, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shichong.name) and player.phase == Player.Start and
      not player:isNude() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

shichong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shichong.name) and
      not player:isNude() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- AI (batch3): show the cheapest card to the friend with fewest cards (they let us draw 2 and take the card), else an
-- enemy with most cards. As the chosen player: an enemy of the shower with >= 3 cards draws nothing for them ->
-- loses 2 cards only if poor; otherwise everyone picks "draw" (friends always).
local function shichongPlan(ai)
  if ai.mem.shichong ~= nil then return ai.mem.shichong end
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  local friend, enemy
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) then
      if not friend or p:getHandcardNum() < friend:getHandcardNum() then friend = p end
    elseif ai:isEnemy(p) then
      if not enemy or #p:getCardIds("he") > #enemy:getCardIds("he") then enemy = p end
    end
  end
  local to = friend or enemy
  ai.mem.shichong = (to and #cards > 0) and { to, { cards[1] } } or false
  return ai.mem.shichong
end
shichong:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = shichongPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = shichongPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})
shichong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local src = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[2] or "") or -1)
    local discard, draw
    for _, c in ipairs(choices) do
      if c:startsWith("tj312__shichong_discard") then discard = c else draw = c end
    end
    if discard and src and ai:isEnemy(src) and #ai.player:getCardIds("he") <= 1 then return { discard }, 1 end
    return { draw or choices[1] }, 1
  end,
})
shichong:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ids = {}
    for _, area in ipairs({ "$Equip", "$Hand" }) do
      for _, pair in ipairs(ai.data.data or {}) do
        if pair[1] == area then table.insertTable(ids, pair[2]) end
      end
    end
    local max = (ai.data.extra_data or {}).max or 2
    return table.slice(ids, 1, max + 1), 1
  end,
})

return shichong
