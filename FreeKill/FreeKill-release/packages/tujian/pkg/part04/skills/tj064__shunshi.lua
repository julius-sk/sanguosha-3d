-- General: 杜夫人 (tj064__dufuren)
-- Skill: 顺世 (tj064__shunshi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shunshi.lua

local shunshi = fk.CreateSkill{
  name = "tj064__shunshi",
}

Fk:loadTranslationTable{
  ["tj064__shunshi"] = "顺世",
  [":tj064__shunshi"] = "准备阶段或当你于回合外受到伤害后，你可以交给一名其他角色一张牌，令你下个摸牌阶段摸牌数、下个出牌阶段使用【杀】的限制次数和可指定目标数、下个弃牌阶段的手牌上限、回合外其他角色计算与你的距离+1。",

  ["#tj064__shunshi-invoke"] = "顺世：你可以交给一名其他角色一张牌，获得“顺世”的各项加成",
  ["@tj064__shunshi"] = "顺世",
}

-- four independent counters, each consumed by "the next" corresponding phase
local m_draw, m_play, m_discard, m_dist =
  "tj064__shunshi_draw", "tj064__shunshi_play", "tj064__shunshi_discard", "tj064__shunshi_dist"

---@param player ServerPlayer
local function updateShow(player)
  local n = math.max(player:getMark(m_draw), player:getMark(m_play), player:getMark(m_discard), player:getMark(m_dist))
  player.room:setPlayerMark(player, "@tj064__shunshi", n)
end

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = shunshi.name,
      prompt = "#tj064__shunshi-invoke",
      cancelable = true,
    })
    if #to > 0 and #cards > 0 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, to, fk.ReasonGive, shunshi.name, nil, false, player)
    if not player.dead then
      for _, m in ipairs({ m_draw, m_play, m_discard, m_dist }) do
        room:addPlayerMark(player, m, 1)
      end
      updateShow(player)
    end
  end,
}

shunshi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shunshi.name) and player.phase == Player.Start and
      not player:isNude() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

shunshi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shunshi.name) and player.room.current ~= player and
      not player:isNude() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

shunshi:addEffect(fk.DrawNCards, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark(m_draw) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.n = data.n + player:getMark(m_draw)
    player.room:setPlayerMark(player, m_draw, 0)
    updateShow(player)
  end,
})

shunshi:addEffect(fk.EventPhaseEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and
      ((player.phase == Player.Play and player:getMark(m_play) > 0) or
      (player.phase == Player.Discard and player:getMark(m_discard) > 0))
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, player.phase == Player.Play and m_play or m_discard, 0)
    updateShow(player)
  end,
})

-- the distance bonus of earlier invocations ends when the player's next turn starts
shunshi:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark(m_dist) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, m_dist, 0)
    updateShow(player)
  end,
})

shunshi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and scope == Player.HistoryPhase and player.phase == Player.Play then
      return player:getMark(m_play)
    end
  end,
  extra_target_func = function(self, player, skill)
    if skill.trueName == "slash_skill" and player.phase == Player.Play then
      return player:getMark(m_play)
    end
  end,
})

shunshi:addEffect("maxcards", {
  correct_func = function(self, player)
    if player.phase == Player.Discard then
      return player:getMark(m_discard)
    end
  end,
})

shunshi:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:getMark(m_dist) > 0 and Fk:currentRoom().current ~= to then
      return to:getMark(m_dist)
    end
  end,
})

-- AI：交一张最不值钱的手牌给队友（下个摸牌阶段多摸一张，等于没亏，还多了杀次数/手牌上限/防御距离）。
-- 有红牌优先交红牌（触发异色：受伤队友回血或自己摸牌）。没有队友或没有手牌就不发动。
local function shunshiPlan(ai)
  if ai.mem.shunshi ~= nil then return ai.mem.shunshi end
  local plan = false
  local to
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not to or (p:isWounded() and not to:isWounded())) then to = p end
  end
  local cards = table.filter(ai:getEnabledCards(), function(id)
    return table.contains(ai.player:getCardIds("h"), id)
  end)
  ai:sortCards(cards, "keep_value")
  if to and #cards > 0 then
    local red = table.find(cards, function(id) 
      local c = Fk:getCardById(id)
      return c.color == Card.Red and c.trueName ~= "peach"
    end)
    plan = { to, red or cards[1] }
  end
  ai.mem.shunshi = plan
  return plan
end
shunshi:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = shunshiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = shunshiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return shunshi
