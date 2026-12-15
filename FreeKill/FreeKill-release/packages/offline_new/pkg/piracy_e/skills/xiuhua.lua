local xiuhua = fk.CreateSkill {
  name = "xiuhua",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["xiuhua"] = "羞花",
  [":xiuhua"] = "锁定技，当你获得其他角色的牌后，其摸等量的牌；〖驿传〗结算后，你和交给你牌最多的角色各回复1点体力并摸三张牌。",
}

---@param player ServerPlayer
---@return boolean
local targetFilter = function(player)
  return not player.dead
end

---@param player ServerPlayer
---@param data MoveCardsData[]
---@return ServerPlayer[]
local getTargets = function(player, data)
  local room = player.room
  local targets = {}
  for _, move in ipairs(data) do
    if move.to == player and move.toArea == Card.PlayerHand and
      move.from and not table.contains(targets, move.from) then
      table.insert(targets, move.from)
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(p)
  end)
end

xiuhua:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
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
    return player:hasSkill(xiuhua.name)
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
        event:setSkillData(self, self.name .. ":" .. player.id, { done = { to }, unDone = targets })
      end
    end
    if to then
      event:setCostData(self, { tos = { to }})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    local n = 0
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and move.from == to then
        n = n + #move.moveInfo
      end
    end
    to:drawCards(n, xiuhua.name)
  end,
})

return xiuhua
