-- General: tj304__mouguotufengji (谋郭图逢纪)  Skill: tj304__chengshi (承势)
-- original
local chengshi = fk.CreateSkill {
  name = "tj304__chengshi",
}

Fk:loadTranslationTable{
  ["tj304__chengshi"] = "承势",
  [":tj304__chengshi"] = "每轮限一次，与你距离最远的角色手牌数为全场最少后（所有结算完成），你可以从你的上家或下家获得一张牌并令其视为使用一张【万箭齐发】。",

  ["#tj304__chengshi-choose"] = "承势：你可以获得上家或下家的一张牌，并令其视为使用一张【万箭齐发】",
}

-- does one of the players farthest from `player` have the (possibly tied) fewest hand cards?
local function conditionHolds(player)
  local room = player.room
  local others = room:getOtherPlayers(player, false)
  if #others == 0 then return false end
  local far = 0
  for _, p in ipairs(others) do
    far = math.max(far, player:distanceTo(p))
  end
  local least = math.huge
  for _, p in ipairs(room.alive_players) do
    least = math.min(least, p:getHandcardNum())
  end
  return table.find(others, function(p)
    return player:distanceTo(p) == far and p:getHandcardNum() == least
  end) ~= nil
end

local function neighbours(player)
  local ret = {}
  for _, p in ipairs({player:getLastAlive(), player:getNextAlive()}) do
    if p ~= player and not p:isNude() then
      table.insertIfNeed(ret, p)
    end
  end
  return ret
end

-- "after all settlement": if the hand change happens inside a card use or a skill effect,
-- wait until the outermost one of those finishes
local function insideSettlement(room, self_inclusive)
  local e = room.logic:getCurrentEvent()
  if e == nil then return false end
  if self_inclusive and (e.event == GameEvent.UseCard or e.event == GameEvent.SkillEffect) then return true end
  return e:findParent(GameEvent.UseCard) ~= nil or e:findParent(GameEvent.SkillEffect) ~= nil
end

local spec = {
  anim_type = "control",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = neighbours(player),
      min_num = 1,
      max_num = 1,
      prompt = "#tj304__chengshi-choose",
      skill_name = chengshi.name,
      cancelable = true,
    })
    if to and #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, "tj304__chengshi_pending", 0)
    if to.dead or to:isNude() then return end
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = chengshi.name,
    })
    if id == nil then return end
    room:obtainCard(player, id, false, fk.ReasonPrey, player, chengshi.name)
    if to.dead then return end
    local card = Fk:cloneCard("archery_attack")
    card.skillName = chengshi.name
    if to:prohibitUse(card) then return end
    local tos = table.filter(room:getOtherPlayers(to, false), function(p)
      return not to:isProhibited(p, card)
    end)
    if #tos == 0 then return end
    room:useVirtualCard("archery_attack", nil, to, tos, chengshi.name, true)
  end,
}

local function usable(player)
  return player:hasSkill(chengshi.name) and player:usedSkillTimes(chengshi.name, Player.HistoryRound) == 0 and
    #neighbours(player) > 0
end

chengshi:addEffect(fk.AfterCardsMove, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    if not usable(player) then return false end
    local changed = false
    for _, move in ipairs(data) do
      if move.toArea == Card.PlayerHand then
        changed = true
      else
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            changed = true
            break
          end
        end
      end
      if changed then break end
    end
    if not changed or not conditionHolds(player) then return false end
    if insideSettlement(player.room, false) then
      player.room:setPlayerMark(player, "tj304__chengshi_pending", 1)
      return false
    end
    return true
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

local delayed = {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    if player:getMark("tj304__chengshi_pending") == 0 then return false end
    if insideSettlement(player.room, false) then return false end
    player.room:setPlayerMark(player, "tj304__chengshi_pending", 0)
    return usable(player) and conditionHolds(player)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
}
chengshi:addEffect(fk.CardUseFinished, delayed)
chengshi:addEffect(fk.AfterSkillEffect, delayed)

-- AI: take a card from the neighbour whose card plus its free 万箭齐发 (which also hits my side) nets the most
chengshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local player = ai.player
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local card = Fk:cloneCard("archery_attack")
      card.skillName = self.skill_name
      local tos = table.filter(ai.room:getOtherPlayers(p, false), function(q) return not p:isProhibited(q, card) end)
      local v = ai:getBenefitOfEvents(function(logic)
        logic:obtainCard(player, p:getCardIds("he")[1], false, fk.ReasonPrey, player, self.skill_name)
        if #tos > 0 then logic:useCard { from = p, tos = tos, card = card } end
      end)
      if v > best_v then best, best_v = p, v end
    end
    if not best then return {}, 0 end
    return { best }, best_v
  end,
})

return chengshi
