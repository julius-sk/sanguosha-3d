-- General: tj315__simahui (司马徽)  Skill: 荐杰
-- adapted from tenyear/pkg/tenyear_huicui/skills/jianjie.lua (FreeKill community package, GPL-3.0)

local tj315__jianjie = fk.CreateSkill {
  name = "tj315__jianjie",
  related_skills = { "tj315__lianhuan", "tj315__huoji", "tj315__yeyan" },
}

Fk:loadTranslationTable{
  ["tj315__jianjie"] = "荐杰",
  [":tj315__jianjie"] = "你的第一个准备阶段，你令两名角色分别获得“龙印”和“凤印”；出牌阶段限一次（你的第一个回合除外），或当拥有“龙印”/“凤印”的角色死亡时，你可以转移“龙印”/“凤印”。拥有 “龙印”/“凤印” 的角色拥有技能“火计”/“连环”；同时拥有“龙印”和“凤印”的角色拥有技能“业炎”。",

  ["@@tj315__dragon_mark"] = "龙印",
  ["@@tj315__phoenix_mark"] = "凤印",
  ["tj315__dragon_mark_move"] = "转移“龙印”",
  ["tj315__phoenix_mark_move"] = "转移“凤印”",
  ["#tj315__dragon_mark-move"] = "荐杰：令一名角色获得 %dest 的“龙印”",
  ["#tj315__phoenix_mark-move"] = "荐杰：令一名角色获得 %dest 的“凤印”",
  ["#tj315__dragon_mark-give"] = "荐杰：令一名角色获得“龙印”",
  ["#tj315__phoenix_mark-give"] = "荐杰：令另一名角色获得“凤印”",

}

local doJianjieMarkChange = function (room, player, mark, acquired, proposer)
  local skill = (mark == "@@tj315__dragon_mark") and "tj315__huoji" or "tj315__lianhuan"
  room:setPlayerMark(player, mark, acquired and 1 or 0)
  if not acquired then skill = "-"..skill end
  room:handleAddLoseSkills(player, skill, nil, false)
  local double_mark = (player:getMark("@@tj315__dragon_mark") > 0 and player:getMark("@@tj315__phoenix_mark") > 0)
  local yy_skill = double_mark and "tj315__yeyan" or "-tj315__yeyan"
  room:handleAddLoseSkills(player, yy_skill, nil, false)
  if acquired then
    proposer:broadcastSkillInvoke("tj315__jianjie")
  end
end

tj315__jianjie:addEffect("active", {
  anim_type = "control",
  can_use = function(self, player)
    return player:getMark("tj315__jianjie-turn") == 0 and player:usedSkillTimes(tj315__jianjie.name, Player.HistoryPhase) == 0
  end,
  interaction = function()
    return UI.ComboBox {choices = {"tj315__dragon_mark_move", "tj315__phoenix_mark_move"}}
  end,
  card_num = 0,
  card_filter = Util.FalseFunc,
  target_num = 2,
  target_filter = function(self, player, to_select, selected)
    if #selected == 2 or not self.interaction.data then return end
    local mark = (self.interaction.data == "tj315__dragon_mark_move") and "@@tj315__dragon_mark" or "@@tj315__phoenix_mark"
    if #selected == 0 then
      return to_select:getMark(mark) > 0
    else
      return to_select:getMark(mark) == 0
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local from = effect.tos[1]
    local to = effect.tos[2]
    local mark = (self.interaction.data == "tj315__dragon_mark_move") and "@@tj315__dragon_mark" or "@@tj315__phoenix_mark"
    doJianjieMarkChange(room, from, mark, false, player)
    doJianjieMarkChange(room, to, mark, true, player)
  end,
})

-- 牌面：你的第一个准备阶段（官方是第一个回合开始时），令两名角色（没有「其他」，可以含自己）分别获得龙印和凤印
tj315__jianjie:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj315__jianjie.name) and player.phase == Player.Start and
      player:getMark("tj315__jianjie-turn") > 0 and player:getMark("tj315__jianjie_given") == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj315__jianjie_given", 1)
    local targets = table.filter(room.alive_players, function(p)
      return p:getMark("@@tj315__dragon_mark") == 0
    end)
    local to
    if #targets > 0 then
      to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj315__dragon_mark-give",
        skill_name = tj315__jianjie.name,
        cancelable = false,
      })[1]
      doJianjieMarkChange(room, to, "@@tj315__dragon_mark", true, player)
    end
    targets = table.filter(room.alive_players, function(p)
      return p:getMark("@@tj315__phoenix_mark") == 0
    end)
    table.removeOne(targets, to)
    if #targets > 0 then
      to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj315__phoenix_mark-give",
        skill_name = tj315__jianjie.name,
        cancelable = false,
      })[1]
      doJianjieMarkChange(room, to, "@@tj315__phoenix_mark", true, player)
    end
  end,
})

tj315__jianjie:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj315__jianjie.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local turn_events = room.logic:getEventsOfScope(GameEvent.Turn, 1, function (e)
      return e.data.who == player
    end, Player.HistoryGame)
    if #turn_events == 1 and turn_events[1].data == data then
      room:setPlayerMark(player, "tj315__jianjie-turn", 1)
    end
  end,
})

tj315__jianjie:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj315__jianjie.name) and (target:getMark("@@tj315__dragon_mark") > 0 or target:getMark("@@tj315__phoenix_mark") > 0)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local gives = {}
    if target:getMark("@@tj315__dragon_mark") > 0 then
      local targets = table.filter(room.alive_players, function(p)
        return p:getMark("@@tj315__dragon_mark") == 0
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj315__dragon_mark-move::"..target.id,
          skill_name = tj315__jianjie.name,
          cancelable = true,
        })
        if #to > 0 then
          table.insert(gives, {"@@tj315__dragon_mark", to[1]})
        end
      end
    end
    if target:getMark("@@tj315__phoenix_mark") > 0 then
      local targets = table.filter(room.alive_players, function(p)
        return p:getMark("@@tj315__phoenix_mark") == 0
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj315__phoenix_mark-move::"..target.id,
          skill_name = tj315__jianjie.name,
          cancelable = true,
        })
        if #to > 0 then
          table.insert(gives, {"@@tj315__phoenix_mark", to[1]})
        end
      end
    end
    if #gives > 0 then
      event:setCostData(self, {extra_data = gives})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, dat in ipairs(event:getCostData(self).extra_data) do
      local mark = dat[1]
      local p = dat[2]
      doJianjieMarkChange(room, p, mark, true, player)
    end
  end,
})

tj315__jianjie:addAcquireEffect(function (self, player, is_start)
  if not is_start and player.room.current == player then
    local room = player.room
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
    if turn_event ~= nil then
      local turn_events = room.logic:getEventsOfScope(GameEvent.Turn, 1, function (e)
        return e.data.who == player
      end, Player.HistoryGame)
      if #turn_events == 1 and turn_events[1] == turn_event then
        room:setPlayerMark(player, "tj315__jianjie-turn", 1)
      end
    end
  end
end)

tj315__jianjie:addLoseEffect(function (self, player)
  local room = player.room
  for _, p in ipairs(room:getAlivePlayers()) do
    doJianjieMarkChange(room, p, "@@tj315__dragon_mark", false)
    doJianjieMarkChange(room, p, "@@tj315__phoenix_mark", false)
  end
end)

-- 龙凤印给其他友方（自己留着会让“隐士”失效）；手牌多的优先；不可取消时实在没有友方才给自己/别人
local function jianjieReceiver(ai, targets, exclude)
  local best
  for _, p in ipairs(targets) do
    if p ~= ai.player and p ~= exclude and ai:isFriend(p) and (best == nil or p:getHandcardNum() > best:getHandcardNum()) then
      best = p
    end
  end
  return best
end
tj315__jianjie:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local to = jianjieReceiver(ai, targets)
    if to then return { to }, 1 end
    if ai.data[3] then return {}, 0 end
    local fallback = table.find(targets, function(p) return ai:isFriend(p) end) or targets[1]
    return { fallback }, 1
  end,
})
-- 出牌阶段：把敌人手里的印转给友方
tj315__jianjie:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    for _, pair in ipairs({ { "@@tj315__dragon_mark", "tj315__dragon_mark_move" }, { "@@tj315__phoenix_mark", "tj315__phoenix_mark_move" } }) do
      for _, holder in ipairs(ai.room.alive_players) do
        if holder:getMark(pair[1]) > 0 and ai:isEnemy(holder) then
          local to = jianjieReceiver(ai, table.filter(ai.room.alive_players, function(p) return p:getMark(pair[1]) == 0 end))
          if to then return { {}, { holder, to }, pair[2] }, 100 end
        end
      end
    end
    return nil
  end,
})

return tj315__jianjie
