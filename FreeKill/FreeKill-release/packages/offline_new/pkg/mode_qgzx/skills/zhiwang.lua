
local zhiwang = fk.CreateSkill{
  name = "ofl_qg__zhiwang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__zhiwang"] = "治妄",
  [":ofl_qg__zhiwang"] = "锁定技，其他角色于非摸牌阶段获得手牌时，你弃置其一张手牌。",

  ["#ofl_qg__zhiwang-discard"] = "治妄：弃置 %dest 一张手牌",

  ["$ofl_qg__zhiwang"] = "罔顾伦常，必受其害。",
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
    if move.to and move.to ~= player and move.toArea == Card.PlayerHand and
      move.to.phase ~= Player.Draw and not move.to:isKongcheng() then
      table.insertIfNeed(targets, move.to)
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(p)
  end)
end

zhiwang:addEffect(fk.AfterCardsMove, {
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
    return player:hasSkill(zhiwang.name)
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
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = room:askToChooseCard(player, {
      target = to,
      flag = "h",
      skill_name = zhiwang.name,
    })
    room:throwCard(card, zhiwang.name, to, player)
  end,
})

return zhiwang
