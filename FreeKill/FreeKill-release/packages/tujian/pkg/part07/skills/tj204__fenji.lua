-- General: 界周泰 (tj204__jiezhoutai) / Skill: 奋激 (tj204__fenji)
-- adapted from ol/pkg/ol_shzl/skills/fenji.lua (FreeKill community package, GPL-3.0)
local tj204__fenji = fk.CreateSkill {
  name = "tj204__fenji",
}

Fk:loadTranslationTable {
  ["tj204__fenji"] = "奋激",
  [":tj204__fenji"] = "当一名角色因另一名角色的弃置或获得而失去牌后，你可以失去1点体力。若如此做，失去牌的角色摸两张牌。如果你因此而进入濒死状态时，你可以令该角色复原武将牌并获得一点护甲。",

  ["#tj204__fenji-invoke"] = "奋激：你可以失去1点体力，令 %dest 摸两张牌",

  ["#tj204__fenji-shield"] = "奋激：你可以令 %dest 复原武将牌并获得1点护甲",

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
        -- 牌面是「失去牌」：手牌和装备区的牌都算
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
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

tj204__fenji:addEffect(fk.AfterCardsMove, {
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
    return player:hasSkill(tj204__fenji.name) and player.hp > 0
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
      skill_name = tj204__fenji.name,
      prompt = "#tj204__fenji-invoke::"..to.id,
    }) then
      event:setCostData(self, {tos = { to }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    local room = player.room
    -- 记下这次失去体力是为谁发动的，进入濒死时用
    room:setPlayerMark(player, "tj204__fenji_to", to.id)
    room:loseHp(player, 1, tj204__fenji.name)
    room:setPlayerMark(player, "tj204__fenji_to", 0)
    if not to.dead then
      to:drawCards(2, tj204__fenji.name)
    end
  end,
})

-- 如果你因此进入濒死状态：可令该角色复原武将牌并获得 1 点护甲
tj204__fenji:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj204__fenji.name) and player:getMark("tj204__fenji_to") ~= 0 then
      local to = player.room:getPlayerById(player:getMark("tj204__fenji_to"))
      return to and not to.dead
    end
  end,
  on_cost = function(self, event, target, player, data)
    local to = player.room:getPlayerById(player:getMark("tj204__fenji_to"))
    if player.room:askToSkillInvoke(player, { skill_name = tj204__fenji.name, prompt = "#tj204__fenji-shield::" .. to.id }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    to:reset()
    if not to.dead then
      player.room:changeShield(to, 1)
    end
  end,
})

-- AI：prompt 里带目标 id。失去体力让队友摸两张：只在体力≥3 时做；濒死时的复原+护甲只给队友
tj204__fenji:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or 0)
    if not (to and ai:isFriend(to)) then return false end
    if prompt:startsWith("#tj204__fenji-shield") then return true end
    return ai.player.hp >= 3
  end,
})

return tj204__fenji
