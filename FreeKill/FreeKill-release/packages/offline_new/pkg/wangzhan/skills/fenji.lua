
local fenji = fk.CreateSkill {
  name = "wzzz__fenji",
}

Fk:loadTranslationTable {
  ["wzzz__fenji"] = "奋激",
  [":wzzz__fenji"] = "当一名角色的手牌被另一名角色弃置或获得时，你可以失去1点体力，然后令失去手牌的角色摸两张牌；"..
  "一名角色的结束阶段，若其没有手牌，你可以失去1点体力，然后令其摸两张牌。",

  ["#wzzz__fenji-invoke"] = "奋激：你可以失去1点体力，令 %dest 摸两张牌",

  ["$wzzz__fenji1"] = "先过我这关！",
  ["$wzzz__fenji2"] = "浴血奋战，至死方休！",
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
    if not table.contains(targets, move.from) and (move.moveReason == fk.ReasonDiscard or move.moveReason == fk.ReasonPrey) then
      if move.from and move.proposer and move.from ~= move.proposer then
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
      prompt = "#wzzz__fenji-invoke::"..to.id,
    }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:loseHp(player, 1, fenji.name)
    if not to.dead then
      to:drawCards(2, fenji.name)
    end
  end,
})

fenji:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fenji.name) and target.phase == Player.Finish and
      player.hp > 0 and target:isKongcheng() and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = fenji.name,
      prompt = "#wzzz__fenji-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, fenji.name)
    if not target.dead then
      target:drawCards(2, fenji.name)
    end
  end,
})

return fenji
