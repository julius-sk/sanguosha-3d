
local ejian = fk.CreateSkill {
  name = "ejian",
}

Fk:loadTranslationTable{
  ["ejian"] = "恶荐",
  [":ejian"] = "你使用锦囊牌结算后，可以令一名目标角色随机获得一张♠牌。有角色失去最后一张因此获得的手牌后，其失去1点体力，你摸一张牌。",

  ["#ejian-choose"] = "恶荐：令一名角色获得一张♠牌，其失去所有“恶荐”牌后失去1点体力且你摸一张牌",
  ["@@ejian-inhand"] = "恶荐",

  ["$ejian1"] = "诱纳后进，秉德无怠！",
  ["$ejian2"] = "此人必能助将军之势。",
}

ejian:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ejian.name) and
      data.card.type == Card.TypeTrick and
      table.find(data.tos, function(p)
        return not p.dead
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = ejian.name,
      min_num = 1,
      max_num = 1,
      targets = data.tos,
      prompt = "#ejian-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = room:getCardsFromPileByRule(".|.|spade")
    room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonJustMove, ejian.name, nil, false, to, { "@@ejian-inhand", player.id })
  end,
})

---@param player ServerPlayer
---@param data MoveCardsData[]
---@return ServerPlayer[]
local getTargets = function(player, data)
  local room = player.room
  local targets = {}
  for _, move in ipairs(data) do
    if move.from and not table.contains(targets, move.from) and
      not table.find(move.from:getCardIds("h"), function (id)
        return Fk:getCardById(id):getMark("@@ejian-inhand") == player.id
      end) then
      for _, info in ipairs(move.moveInfo) do
        if info.fromArea == Card.PlayerHand and
          info.beforeCard:getMark("@@ejian-inhand") == player.id then
          table.insert(targets, move.from)
          break
        end
      end
    end
  end
  return targets
end

ejian:addEffect(fk.AfterCardsMove, {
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
    return player:hasSkill(ejian.name)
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
        to = p
        break
      end
    else
      targets = getTargets(player, data)
      if #targets > 0 then
        room:sortByAction(targets)
        to = table.remove(targets, 1)
        event:setSkillData(self, ejian.name .. ":" .. player.id, { done = { to }, unDone = targets })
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
    if not to.dead then
      room:loseHp(to, 1, ejian.name)
    end
    if not player.dead then
      player:drawCards(1, ejian.name)
    end
  end,
})

return ejian
