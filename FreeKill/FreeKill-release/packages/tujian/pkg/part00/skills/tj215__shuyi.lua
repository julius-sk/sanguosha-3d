-- General: 界步练师 (tj215__jiebulianshi)
-- Skill: 淑懿 (tj215__shuyi)
-- original
local shuyi = fk.CreateSkill {
  name = "tj215__shuyi",
}

Fk:loadTranslationTable{
  ["tj215__shuyi"] = "淑懿",
  [":tj215__shuyi"] = "当其他角色于其出牌阶段使用第一张牌后，你可以选择一项：1.重铸X张与此牌花色相同的牌，然后其本回合手牌上限+X；2.将X张与此牌字数相同的牌交给该角色然后其随后使用的X张牌不可被响应。",

  ["tj215__shuyi_recast"] = "重铸任意张同花色的牌，其本回合手牌上限+X",
  ["tj215__shuyi_give"] = "交给其任意张牌名字数相同的牌，其随后使用的X张牌不可被响应",
  ["#tj215__shuyi-invoke"] = "淑懿：%dest 使用了%arg，你可以选择一项",
  ["#tj215__shuyi-recast"] = "淑懿：重铸任意张与%arg花色相同的牌，%dest 本回合手牌上限+X",
  ["#tj215__shuyi-give"] = "淑懿：将任意张与%arg牌名字数相同的牌交给 %dest，其随后使用的X张牌不可被响应",
  ["@tj215__shuyi"] = "淑懿",
}

local function nameLen(card)
  return Fk:translate(card.trueName, "zh_CN"):len()
end

---@return integer[], integer[]
local function getShuyiCards(player, card)
  local recast, give = {}, {}
  for _, id in ipairs(player:getCardIds("he")) do
    local c = Fk:getCardById(id)
    if card.suit ~= Card.NoSuit and c.suit == card.suit then
      table.insert(recast, id)
    end
    if nameLen(c) == nameLen(card) then
      table.insert(give, id)
    end
  end
  return recast, give
end

shuyi:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target ~= player and player:hasSkill(shuyi.name) and not target.dead and
      target.phase == Player.Play and not player:isNude() then
      local room = player.room
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event == nil then return false end
      local first = room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == target
      end, Player.HistoryPhase)
      if #first == 0 or first[1].id ~= use_event.id then return false end
      local recast, give = getShuyiCards(player, data.card)
      return #recast > 0 or #give > 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local recast, give = getShuyiCards(player, data.card)
    local choices = {}
    if #recast > 0 then table.insert(choices, "tj215__shuyi_recast") end
    if #give > 0 then table.insert(choices, "tj215__shuyi_give") end
    if #choices == 0 then return false end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "tj215__shuyi_recast", "tj215__shuyi_give", "Cancel" },
      skill_name = shuyi.name,
      prompt = "#tj215__shuyi-invoke::" .. target.id .. ":" .. data.card:toLogString(),
    })
    if choice ~= "tj215__shuyi_recast" and choice ~= "tj215__shuyi_give" then return false end
    local ids = choice == "tj215__shuyi_recast" and recast or give
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = #ids,
      include_equip = true,
      skill_name = shuyi.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = (choice == "tj215__shuyi_recast" and "#tj215__shuyi-recast::" or "#tj215__shuyi-give::") ..
        target.id .. ":" .. data.card:toLogString(),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local n = #dat.cards
    if dat.choice == "tj215__shuyi_recast" then
      room:recastCard(dat.cards, player, shuyi.name)
      if not target.dead then
        room:addPlayerMark(target, MarkEnum.AddMaxCardsInTurn, n)
      end
    else
      room:moveCardTo(dat.cards, Card.PlayerHand, target, fk.ReasonGive, shuyi.name, nil, false, player)
      if not target.dead then
        room:addPlayerMark(target, "@tj215__shuyi", n)
      end
    end
  end,
})

-- the next X cards used by the marked character cannot be responded to
shuyi:addEffect(fk.CardUsing, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj215__shuyi") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@tj215__shuyi", 1)
    data.disresponsiveList = table.simpleClone(room.players)
  end,
})

-- AI：只帮友方。手里有字数相同的牌且牌够多时交给其（≤2张，令其后续牌不可响应），否则重铸同花色的废牌（≤2张）
local function shuyiTarget(ai, prompt)
  local parts = (prompt or ""):split(":")
  return parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
end
shuyi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = shuyiTarget(ai, ai.data[6])
    if not (to and ai:isFriend(to)) then return { "Cancel" }, 0 end
    if table.contains(choices, "tj215__shuyi_give") and #ai.player:getCardIds("he") >= 3 then
      return { "tj215__shuyi_give" }, 1
    end
    if table.contains(choices, "tj215__shuyi_recast") then return { "tj215__shuyi_recast" }, 1 end
    return { "Cancel" }, 0
  end,
})
shuyi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local name = Fk:getCardById(id).trueName
      return name ~= "peach" and name ~= "nullification"
    end)
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, math.min(2, #cards) + 1), 1
  end,
})

return shuyi
