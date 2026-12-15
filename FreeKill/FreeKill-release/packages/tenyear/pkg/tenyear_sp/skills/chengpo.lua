
local chengpo = fk.CreateSkill {
  name = "chengpo",
}

Fk:loadTranslationTable{
  ["chengpo"] = "惩魄",
  [":chengpo"] = "领域3，领域内其他角色每阶段每获得两次牌，若其本回合未对你造成过伤害，其随机弃置一张牌。"..
  "每回合结束时，若有角色因此弃置牌总数大于等于体力值，你可以对其造成弃牌总数点伤害并重置其总数。",

  ["@chengpo_record"] = "惩魄",
  ["#chengpo-invoke"] = "惩魄：你可以对 %dest 造成%arg点伤害！",

  ["$chengpo1"] = "龙枪破冥狱，万罪皆当休！",
  ["$chengpo2"] = "窃天食义者，当乞今日命定之死！",
}

--TODO: 似乎需要一个getField之类的函数，领域n也不是固定的
---@param player ServerPlayer
---@param target ServerPlayer
---@param n integer
---@return boolean
local inField = function (player, target, n)
  local tmp = player
  for _ = 0, n do
    if tmp == target then
      return true
    else
      tmp = tmp.next
    end
  end
  tmp = target
  for _ = 0, n do
    if tmp == player then
      return true
    else
      tmp = tmp.next
    end
  end
  return false
end

---@param player ServerPlayer
---@return boolean
local targetFilter = function(player)
  return not player:isNude()
end

---@param player ServerPlayer
---@param data MoveCardsData[]
---@return ServerPlayer[]
local getTargets = function(player, data)
  local room = player.room
  local all_targets = {}
  for _, move in ipairs(data) do
    if move.to and move.to ~= player and inField(player, move.to, 3) and
      move.toArea == Card.PlayerHand and
      not table.contains(all_targets, move.to) then
      table.insert(all_targets, move.to)
    end
  end
  if #all_targets == 0 then return {} end
  room.logic:getActualDamageEvents(1, function (e)
    if e.data.to == player then
      table.removeOne(all_targets, e.data.from)
    end
  end, Player.HistoryTurn)
  if #all_targets == 0 then return {} end
  local count = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
    if e.id < room.logic:getCurrentEvent().id then
      local tmp_targets = {}
      for _, move in ipairs(e.data) do
        if move.to and table.contains(all_targets, move.to) and move.toArea == Card.PlayerHand then
          table.insert(tmp_targets, move.to)
        end
      end
      if #tmp_targets > 0 then
        table.insertTable(count, tmp_targets)
      end
    end
  end, Player.HistoryPhase)
  local targets = {}
  for _, p in ipairs(all_targets) do
    if #table.filter(count, function (p2)
      return p == p2
    end) % 2 == 1 then
      table.insert(targets, p)
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(p)
  end)
end

chengpo:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  trigger_times = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getSkillData(self, self.name .. ":" .. player.id)
    if targets then
      return #table.filter(targets.unDone, function (p)
        return targetFilter(p)
      end) + (event.invoked_times[self.name] or 0)
    else
      return #getTargets(player, data)
    end
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chengpo.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getSkillData(self, self.name .. ":" .. player.id)
    local to
    if targets then
      while #targets.unDone > 0 do
        local p = table.remove(targets.unDone, 1)
        table.insert(targets.done, p)
        if targetFilter(p) then
          to = p
          break
        end
      end
    else
      targets = getTargets(player, data)
      if #targets > 0 then
        room:sortByAction(targets)
        to = table.remove(targets, 1)
        event:setSkillData(self, chengpo.name .. ":" .. player.id, { done = { to }, unDone = targets })
      end
    end
    if to then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = table.filter(to:getCardIds("he"), function (id)
      return not to:prohibitDiscard(id)
    end)
    if #cards > 0 then
      room:addPlayerMark(to, "@chengpo_record")
      cards = room:tableRandomPick(cards, 1)
      room:throwCard(cards, chengpo.name, to, to)
    end
  end,
})

chengpo:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(chengpo.name) then
      for _, p in ipairs(player.room.alive_players) do
        local chengpoRecord = p:getMark("@chengpo_record")
        if chengpoRecord > 0 and chengpoRecord >= p.hp then
          return true
        end
      end
    end
  end,
  on_trigger = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    for _, p in ipairs(player.room.alive_players) do
      local chengpoRecord = p:getMark("@chengpo_record")
      if chengpoRecord > 0 and chengpoRecord >= p.hp then
        table.insert(targets, p)
      end
    end
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if not player:hasSkill(chengpo.name) then return end
      local chengpoRecord = p:getMark("@chengpo_record")
      if p:isAlive() and chengpoRecord > 0 then
        event:setCostData(self, { tos = { p }, n = chengpoRecord })
        self:doCost(event, target, player, data)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = event:getCostData(self).n
      if room:askToSkillInvoke(player, {
        skill_name = chengpo.name,
        prompt = "#chengpo-invoke::"..to.id..":"..n,
      }) then
      event:setCostData(self, { tos = { to }, n = n })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = event:getCostData(self).n

    room:setPlayerMark(to, "@chengpo_record", 0)
    room:damage{
      from = player,
      to = to,
      damage = n,
      skillName = chengpo.name,
    }
  end,
})

chengpo:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local target = ai.room:getPlayerById(tonumber(string.split(ai.data[2], ":")[3]))
    local n = tonumber(string.split(ai.data[2], ":")[4])
    return ai:getBenefitOfEvents(function(logic)
      logic:damage{
        from = ai.player,
        to = target,
        damage = n,
      }
    end) >= 0
  end,
})

return chengpo
