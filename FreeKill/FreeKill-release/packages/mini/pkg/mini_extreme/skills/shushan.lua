local shushan = fk.CreateSkill{
  name = "mini__shushan",
}

Fk:loadTranslationTable{
  ["mini__shushan"] = "淑善",
  [":mini__shushan"] = "每回合限一次，当一名角色失去装备区或手牌区最后一张牌后，你可以令其摸X张牌（X为你当前体力值），"..
  "然后若其体力值不大于你，其回复1点体力。",

  ["#mini__shushan-invoke"] = "淑善：是否令 %dest 摸%arg张牌？",

  ["$mini__shushan1"] = "",
  ["$mini__shushan2"] = "",
}

---@param target ServerPlayer
---@return boolean
local targetFilter = function(target)
  return not target.dead
end

---@param player ServerPlayer
---@param data MoveCardsData[]
---@return ServerPlayer[]
local getTargets = function(player, data)
  local room = player.room
  local targets = {}
  for _, move in ipairs(data) do
    if move.from and not table.contains(targets, move.from) and
      (move.from:isKongcheng() or #move.from:getCardIds("e") == 0) then
      for _, info in ipairs(move.moveInfo) do
        if (move.from:isKongcheng() and info.fromArea == Card.PlayerHand) or
          (#move.from:getCardIds("e") == 0 and info.fromArea == Card.PlayerEquip) then
          table.insert(targets, move.from)
          break
        end
      end
    end
  end
  return table.filter(targets, function (p)
    return targetFilter(player, p)
  end)
end

shushan:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  trigger_times = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getSkillData(self, self.name .. ":" .. player.id)
    if targets then
      return math.min(#table.filter(targets.unDone, function(p)
        return targetFilter(player, p)
      end) + (event.invoked_times[self.name] or 0), 1)
    else
      return math.min(#getTargets(player, data), 1)
    end
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shushan.name) and
      player.hp > 0 and player:usedSkillTimes(shushan.name, Player.HistoryTurn) == 0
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
      skill_name = shushan.name,
      prompt = "#mini__shushan-invoke::"..to.id..":"..player.hp,
    }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    to:drawCards(player.hp, shushan.name)
    if not to.dead and to.hp <= player.hp then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = shushan.name,
      }
    end
  end,
})

return shushan
