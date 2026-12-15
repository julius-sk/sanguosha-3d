
local jiyuan = fk.CreateSkill{
  name = "ofl__jiyuan",
}

Fk:loadTranslationTable{
  ["ofl__jiyuan"] = "急援",
  [":ofl__jiyuan"] = "当一名角色受到伤害后或当你交给一名其他角色牌后，你可以与其各摸一张牌。",

  ["#ofl__jiyuan-invoke"] = "急援：是否与 %dest 各摸一张牌？",

  ["$ofl__jiyuan1"] = "蔡瑁设计害君，君还当速去。",
  ["$ofl__jiyuan2"] = "蔡氏欲先斩后奏，将军不可不知啊。",
}

jiyuan:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiyuan.name) and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = jiyuan.name,
      prompt = "#ofl__jiyuan-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jiyuan.name)
    if not target.dead then
      target:drawCards(1, jiyuan.name)
    end
  end,
})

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
    if move.moveReason == fk.ReasonGive and move.proposer == player and
      move.to and move.to ~= player and not table.contains(targets, move.to) then
      table.insert(targets, move.to)
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(p)
  end)
end

jiyuan:addEffect(fk.AfterCardsMove, {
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
    return player:hasSkill(jiyuan.name)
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
      skill_name = jiyuan.name,
      prompt = "#ofl__jiyuan-invoke::"..to.id,
    }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jiyuan.name)
    local to = event:getCostData(self).tos[1]
    if not to.dead then
      to:drawCards(1, jiyuan.name)
    end
  end,
})

jiyuan:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local target = ai.room:getPlayerById(tonumber(string.split(ai.data[2], ":")[3]))
    local player = ai.player
    return ai:getBenefitOfEvents(function(logic)
      logic:drawCards(player, 1, jiyuan.name)
      logic:drawCards(target, 1, jiyuan.name)
    end) >= 0
  end,
})

return jiyuan
