-- General: tj254__zhouyi (周夷)  Skill: 逐寇
-- adapted from tenyear/pkg/tenyear_sp/skills/zhukou.lua

local zhukou = fk.CreateSkill {
  name = "tj254__zhukou",
}

Fk:loadTranslationTable{
  ["tj254__zhukou"] = "逐寇",
  [":tj254__zhukou"] = "当你于每回合第一次造成伤害后，你可以摸X张牌（X为本回合你使用的手牌数）。每个回合的结束阶段，你可以对两名成为过你牌的目标且本回合未受到过伤害的其他角色各造成1点火焰伤害。",

  ["#tj254__zhukou-invoke"] = "逐寇：你可以摸%arg张牌",
  ["#tj254__zhukou-choose"] = "逐寇：你可以对两名本回合成为过你牌的目标且未受到过伤害的其他角色各造成1点火焰伤害",
}

zhukou:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zhukou.name) then
      local room = player.room
      if room.logic:getCurrentEvent():findParent(GameEvent.Turn, true) == nil then return false end
      local damage_events = room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player
      end, Player.HistoryTurn)
      if #damage_events == 1 and damage_events[1].data == data then
        local n = #room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
          return e.data.from == player and e.data:isUsingHandcard(player)
        end, Player.HistoryTurn)
        if n > 0 then
          event:setCostData(self, { choice = n })
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhukou.name,
      prompt = "#tj254__zhukou-invoke:::" .. event:getCostData(self).choice,
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(event:getCostData(self).choice, zhukou.name)
  end,
})

---@param player ServerPlayer
---@return ServerPlayer[]
local function getTargets(player)
  local room = player.room
  local targets = {}
  room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
    local use = e.data
    if use.from == player then
      for _, p in ipairs(use.tos) do
        if p ~= player and not p.dead then
          table.insertIfNeed(targets, p)
        end
      end
    end
    return false
  end, Player.HistoryTurn)
  if #targets == 0 then return targets end
  room.logic:getActualDamageEvents(1, function(e)
    table.removeOne(targets, e.data.to)
    return false
  end, Player.HistoryTurn)
  return targets
end

zhukou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhukou.name) and target.phase == Player.Finish and #getTargets(player) > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = getTargets(player),
      min_num = 2,
      max_num = 2,
      prompt = "#tj254__zhukou-choose",
      skill_name = zhukou.name,
      cancelable = true,
    })
    if #tos == 2 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = zhukou.name,
        }
      end
    end
  end,
})

-- AI：摸牌总是发动；结束阶段的火焰伤害只在可选的两人都是敌人时发动（挑收益最高的两名敌人）。
zhukou:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
zhukou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local scored = {}
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:damage { from = ai.player, to = p, damage = 1, damageType = fk.FireDamage, skillName = zhukou.name }
        end)
        if v > 0 then table.insert(scored, { p, v }) end
      end
    end
    if #scored < 2 then return {}, 0 end
    table.sort(scored, function(a, b) return a[2] > b[2] end)
    return { scored[1][1], scored[2][1] }, scored[1][2] + scored[2][2]
  end,
})

return zhukou
