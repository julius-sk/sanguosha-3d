
local qingjian = fk.CreateSkill({
  name = "mou__qingjian",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryRound] = 1,
      }
    end
    return ret
  end,
})

Fk:loadTranslationTable{
  ["mou__qingjian"] = "清俭",
  [":mou__qingjian"] = "每轮每名角色限一次，一名角色的仅一张牌被弃置后，你可以令其获得之，然后你摸一张牌。",

  ["#mou__qingjian-invoke"] = "清俭：你可以令 %dest 获得%arg，你摸一张牌",

  ["$mou__qingjian1"] = "如今乱世，还是当以俭治军。",
  ["$mou__qingjian2"] = "浮奢之举，非是正道。",
}

---@param target ServerPlayer
---@return integer | nil
local getId = function(data, target)
  for _, move in ipairs(data) do
    if move.from == target and move.moveReason == fk.ReasonDiscard then
      for _, info in ipairs(move.moveInfo) do
        if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
          table.contains(target.room.discard_pile, info.cardId) then
          return info.cardId
        end
      end
    end
  end
  return nil
end

---@param player ServerPlayer
---@param data MoveCardsData[]
---@return ServerPlayer[]
local getTargets = function(player, data)
  local room = player.room
  local mapper = {}
  for _, move in ipairs(data) do
    if move.from and not move.from.dead and move.moveReason == fk.ReasonDiscard and
      qingjian:withinBranchTimesLimit(player, tostring(move.from.id), Player.HistoryRound) then
      for _, info in ipairs(move.moveInfo) do
        if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
          mapper[move.from] = mapper[move.from] or {}
          table.insertIfNeed(mapper[move.from], info.cardId)
        end
      end
    end
  end
  local targets = {}
  for p, ids in pairs(mapper) do
    if #ids == 1 and table.contains(room.discard_pile, ids[1]) then
      table.insert(targets, p)
    end
  end
  return targets
end

qingjian:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  trigger_times = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getSkillData(self, self.name .. ":" .. player.id)
    if targets then
      return #targets.unDone + (event.invoked_times[self.name] or 0)
    else
      return #getTargets(player, data)
    end
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qingjian.name)
  end,
  on_trigger = function(self, event, target, player, data)
    event:setSkillData(self, "cancel_cost", false)
    self:doCost(event, target, player, data)
    event:setSkillData(self, "cancel_cost", false)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getSkillData(self, self.name .. ":" .. player.id)
    local to
    if targets then
      while #targets.unDone > 0 do
        local p = table.remove(targets.unDone, 1)
        table.insert(targets.done, p)
        if not p.dead and getId(data, p) then
          to = p
          break
        end
      end
    else
      targets = getTargets(player, data)
      if #targets > 0 then
        room:sortByAction(targets)
        to = table.remove(targets, 1)
        event:setSkillData(self, qingjian.name .. ":" .. player.id, { done = { to }, unDone = targets })
      end
    end
    if to then
      local id = getId(data, to)
      if id and room:askToSkillInvoke(player, {
        skill_name = qingjian.name,
        prompt = "#mou__qingjian-invoke::"..to.id..":"..Fk:getCardById(id):toLogString(),
      }) then
        event:setCostData(self, { tos = { to }, history_branch = tostring(to.id), id = id })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:moveCardTo(event:getCostData(self).id, Card.PlayerHand, to, fk.ReasonJustMove, qingjian.name, nil, true, to)
    if not player.dead then
      player:drawCards(1, qingjian.name)
    end
  end,
})

return qingjian
