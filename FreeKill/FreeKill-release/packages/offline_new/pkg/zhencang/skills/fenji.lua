
local fenji = fk.CreateSkill {
  name = "fhyx_ex__fenji",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryTurn] = 1,
      }
    end
    return ret
  end,
}

Fk:loadTranslationTable {
  ["fhyx_ex__fenji"] = "奋激",
  [":fhyx_ex__fenji"] = "每回合每名角色限一次，一名角色非因使用或打出而失去手牌后，你可以失去1点体力，该角色摸两张牌。",

  ["#fhyx_ex__fenji-invoke"] = "奋激：你可以失去1点体力，令 %dest 摸两张牌",

  ["$fhyx_ex__fenji1"] = "",
  ["$fhyx_ex__fenji2"] = "",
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
    if not table.contains(targets, move.from) and move.moveReason ~= fk.ReasonUse and move.moveReason ~= fk.ReasonResponse then
      if move.from and fenji:withinBranchTimesLimit(player, tostring(move.from.id), Player.HistoryTurn) then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            table.insert(targets, move.from)
            break
          end
        end
      end
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(p)
  end)
end

fenji:addEffect(fk.AfterCardsMove, {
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
    return player:hasSkill(fenji.name) and player.hp > 0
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
        event:setSkillData(self, fenji.name .. ":" .. player.id, { done = { to }, unDone = targets })
      end
    end
    if to and player.room:askToSkillInvoke(player, {
      skill_name = fenji.name,
      prompt = "#fhyx_ex__fenji-invoke::"..to.id,
    }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player:addSkillBranchUseHistory(fenji.name, tostring(to.id), 1)
    player.room:loseHp(player, 1, fenji.name)
    if not to.dead then
      to:drawCards(2, fenji.name)
    end
  end,
})

return fenji
