local wandou = fk.CreateSkill {
  name = "wandou",
}

Fk:loadTranslationTable{
  ["wandou"] = "玩斗",
  [":wandou"] = "当一名选手“退赛”时，你可以令其体力值调整为1。",

  ["#wandou-invoke"] = "玩斗：是否令 %dest 体力值调整为1？",
}

---@param player ServerPlayer
---@return boolean
local targetFilter = function(player)
  return not player.dead and player.hp ~= 1
end

---@param player ServerPlayer
---@param data MoveCardsData[]
---@return ServerPlayer[]
local getTargets = function(player, data)
  local targets = {}
  for _, move in ipairs(data) do
    if move.from and not table.contains(targets, move.from) then
      for _, info in ipairs(move.moveInfo) do
        if Fk:getCardById(info.cardId).name == "ofl__horsewhip" and info.fromArea == Card.PlayerEquip then
          table.insert(targets, move.from)
          break
        end
      end
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(p)
  end)
end

wandou:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  trigger_times = function(self, event, target, player, data)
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
    return player:hasSkill(wandou.name)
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
    if to and player.room:askToSkillInvoke(player, {
      skill_name = wandou.name,
      prompt = "#wandou-invoke::"..to.id,
    }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = 1 - to.hp
    if n > 0 then
      room:changeHp(to, math.min(n, to:getLostHp()), nil, wandou.name)
    else
      room:broadcastPlaySound("./audio/system/losehp")
      room:changeHp(to, n, nil, wandou.name)
    end
  end,
})

return wandou
