-- General: tj223__jiezhuranzhuhuan (界朱然朱桓)  Skill: tj223__danshou (胆守)
-- adapted from tenyear/pkg/tenyear_ex/skills/danshou.lua (GPL-3.0)
local danshou = fk.CreateSkill {
  name = "tj223__danshou",
}

Fk:loadTranslationTable{
  ["tj223__danshou"] = "胆守",
  [":tj223__danshou"] = "①每回合限一次，当你成为非装备牌的目标后，你可以摸2X张牌； ②一名其他角色的结束阶段，若你本回合没有发动此技能摸过牌，你可以摸X张牌，你可以弃置其手牌数张牌，对其造成1点火焰伤害。（X为你本回合成为过非装备牌目标的次数）",

  ["@tj223__danshou-turn"] = "胆守",
  ["#tj223__danshou-draw"] = "胆守：你可以摸%arg张牌",
  ["#tj223__danshou-draw2"] = "胆守：%dest 的结束阶段，你可以摸%arg张牌",
  ["#tj223__danshou-damage"] = "胆守：你可以对 %dest 造成1点火焰伤害",
  ["#tj223__danshou-discard"] = "胆守：你可以弃置%arg张牌，对 %dest 造成1点火焰伤害",
}

-- X: number of non-equip card uses that targeted the player this turn
local function getX(player)
  return #player.room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
    local use = e.data
    return use.card.type ~= Card.TypeEquip and table.contains(use.tos, player)
  end, Player.HistoryTurn)
end

danshou:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(danshou.name) and data.card.type ~= Card.TypeEquip and
      player:getMark("tj223__danshou_drew-turn") == 0 and getX(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = 2 * getX(player)
    if room:askToSkillInvoke(player, {
      skill_name = danshou.name,
      prompt = "#tj223__danshou-draw:::"..n,
    }) then
      event:setCostData(self, {choice = n})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj223__danshou_drew-turn", 1)
    room:setPlayerMark(player, "@tj223__danshou-turn", 0)
    player:drawCards(event:getCostData(self).choice, danshou.name)
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.type ~= Card.TypeEquip and player:hasSkill(danshou.name, true) and
      player:getMark("tj223__danshou_drew-turn") == 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj223__danshou-turn", getX(player))
  end,
})

-- ask the discard cost for the fire damage; returns the chosen cards ({} when the target has no hand cards) or nil
local function askDamage(room, player, target)
  local n = target:getHandcardNum()
  if n == 0 then
    if room:askToSkillInvoke(player, {
      skill_name = danshou.name,
      prompt = "#tj223__danshou-damage::"..target.id,
    }) then
      return {}
    end
    return nil
  end
  if #table.filter(player:getCardIds("he"), function(id) return not player:prohibitDiscard(id) end) < n then
    return nil
  end
  local cards = room:askToDiscard(player, {
    min_num = n,
    max_num = n,
    include_equip = true,
    skill_name = danshou.name,
    cancelable = true,
    prompt = "#tj223__danshou-discard::"..target.id..":" .. n,
    skip = true,
  })
  if cards and #cards == n then
    return cards
  end
  return nil
end

danshou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(danshou.name) and target ~= player and target.phase == Player.Finish and
      player:getMark("tj223__danshou_drew-turn") == 0 and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = getX(player)
    if x > 0 and room:askToSkillInvoke(player, {
      skill_name = danshou.name,
      prompt = "#tj223__danshou-draw2::"..target.id..":"..x,
    }) then
      event:setCostData(self, {tos = {target}, choice = x})
      return true
    end
    -- no draw: the skill is only used if the damage part is chosen
    local cards = askDamage(room, player, target)
    if cards then
      event:setCostData(self, {tos = {target}, choice = 0, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local cards = dat.cards
    if dat.choice > 0 then
      room:setPlayerMark(player, "@tj223__danshou-turn", 0)
      player:drawCards(dat.choice, danshou.name)
      if player.dead or target.dead then return end
      cards = askDamage(room, player, target)
    end
    if cards == nil then return end
    if #cards > 0 then
      room:throwCard(cards, danshou.name, player, player)
    end
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = danshou.name,
      }
    end
  end,
})

danshou:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj223__danshou-turn", 0)
end)

-- AI: always take the draws; fire damage on an enemy for free, or for a 1-card fee (2 cards when it
-- would kill or my hand is big), never paying with a peach.
local function promptTarget(ai)
  return ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
end
danshou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if (ai.data[2] or ""):startsWith("#tj223__danshou-damage") then
      local to = promptTarget(ai)
      return to ~= nil and ai:isEnemy(to)
    end
    return true
  end,
})
danshou:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local to = promptTarget(ai)
    local n = ai.data[4].min_num or 1
    if not (to and ai:isEnemy(to)) then return {}, 0 end
    if n > 2 or (n == 2 and to.hp > 1 and #ai.player:getCardIds("he") < 5) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards < n then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, n + 1), 1
  end,
})

return danshou
