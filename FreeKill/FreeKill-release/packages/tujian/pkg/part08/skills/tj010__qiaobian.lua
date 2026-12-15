-- General: 谋张郃 (tj010__mouzhanghe)
-- Skill: 巧变 (tj010__qiaobian)
-- adapted from shzl/pkg/mountain/skills/qiaobian.lua (phase skipping frame), effects are original

local qiaobian = fk.CreateSkill {
  name = "tj010__qiaobian",
}

Fk:loadTranslationTable{
  ["tj010__qiaobian"] = "巧变",
  [":tj010__qiaobian"] = "每轮开始时，你可以与一名上轮未选择过的角色各摸一张牌；本轮其回合内：你可以弃置一张牌跳过其一个主要阶段，若为：判定阶段，视为使用一张无距离限制的【杀】；摸牌阶段，其获得至多两名角色各一张手牌；出牌阶段，其可以将一张牌当一张仅能指定单目标的即时牌使用；弃牌阶段，移动场上一张牌。",

  ["#tj010__qiaobian-choose"] = "巧变：你可以与一名角色各摸一张牌，本轮其回合内你可以弃牌跳过其一个主要阶段",
  ["#tj010__qiaobian-invoke"] = "巧变：你可以弃置一张牌，跳过 %dest 的 %arg",
  ["#tj010__qiaobian-slash"] = "巧变：视为使用一张无距离限制的【杀】",
  ["#tj010__qiaobian-prey"] = "巧变：你可以获得至多两名角色各一张手牌",
  ["#tj010__qiaobian-use"] = "巧变：你可以将一张牌当一张仅能指定单目标的即时牌使用",
  ["#tj010__qiaobian-move"] = "巧变：请选择两名角色，移动场上的一张牌",
  ["@@tj010__qiaobian-round"] = "巧变",
}

-- whether p is the role chosen by this skill in the previous round
local function chosenLastRound(player, p)
  local mark = player:getTableMark("tj010__qiaobian_last")
  return mark[1] == p.id and mark[2] == (Fk:currentRoom():getBanner("RoundCount") or 0) - 1
end

qiaobian:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qiaobian.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not chosenLastRound(player, p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not chosenLastRound(player, p)
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = qiaobian.name,
      prompt = "#tj010__qiaobian-choose",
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
    room:setPlayerMark(player, "tj010__qiaobian_last", { to.id, room:getBanner("RoundCount") or 0 })
    room:addTableMarkIfNeed(to, "@@tj010__qiaobian-round", player.id)
    player:drawCards(1, qiaobian.name)
    if not to.dead then
      to:drawCards(1, qiaobian.name)
    end
  end,
})

qiaobian:addEffect(fk.EventPhaseChanging, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and not player.dead and not target.dead and
      table.contains(target:getTableMark("@@tj010__qiaobian-round"), player.id) and
      player:getMark("tj010__qiaobian_skipped-turn") == 0 and
      not data.skipped and not player:isNude() and
      data.phase >= Player.Judge and data.phase <= Player.Discard
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      skill_name = qiaobian.name,
      cancelable = true,
      min_num = 1,
      max_num = 1,
      include_equip = true,
      prompt = "#tj010__qiaobian-invoke::"..target.id..":"..Util.PhaseStrMapper(data.phase),
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.skipped = true
    room:setPlayerMark(player, "tj010__qiaobian_skipped-turn", 1)
    room:throwCard(event:getCostData(self).cards, qiaobian.name, player, player)
    if data.phase == Player.Judge then
      if player.dead then return end
      room:askToUseVirtualCard(player, {
        name = "slash",
        skill_name = qiaobian.name,
        prompt = "#tj010__qiaobian-slash",
        cancelable = false,
        extra_data = { bypass_distances = true, bypass_times = true, extraUse = true },
      })
    elseif data.phase == Player.Draw then
      if target.dead then return end
      local targets = table.filter(room:getOtherPlayers(target, false), function(p)
        return not p:isKongcheng()
      end)
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(target, {
        min_num = 1,
        max_num = 2,
        targets = targets,
        skill_name = qiaobian.name,
        prompt = "#tj010__qiaobian-prey",
        cancelable = true,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        for _, p in ipairs(tos) do
          if target.dead then return end
          if not p.dead and not p:isKongcheng() then
            local card_id = room:askToChooseCard(target, {
              skill_name = qiaobian.name,
              target = p,
              flag = "h",
            })
            room:obtainCard(target, card_id, false, fk.ReasonPrey, target, qiaobian.name)
          end
        end
      end
    elseif data.phase == Player.Play then
      if target.dead or target:isNude() then return end
      local names = table.filter(Fk:getAllCardNames("bt"), function(name)
        local c = Fk:cloneCard(name)
        return not c.multiple_targets and not c.is_passive
      end)
      if #names == 0 then return end
      room:askToUseVirtualCard(target, {
        name = names,
        skill_name = qiaobian.name,
        prompt = "#tj010__qiaobian-use",
        cancelable = true,
        card_filter = { n = 1 },
        extra_data = { bypass_times = true, extraUse = true },
      })
    elseif data.phase == Player.Discard then
      if player.dead then return end
      local targets = room:askToChooseToMoveCardInBoard(player, {
        prompt = "#tj010__qiaobian-move",
        skill_name = qiaobian.name,
        cancelable = false,
      })
      if #targets == 2 then
        room:askToMoveCardInBoard(player, {
          target_one = targets[1],
          target_two = targets[2],
          skill_name = qiaobian.name,
        })
      end
    end
  end,
})

-- AI：每轮选手牌最多的敌人，弃一张最不值钱的牌跳过其出牌阶段；队友有判定牌时跳判定（视为出杀）、
-- 手牌超上限时跳弃牌（移动敌人装备到己方空栏）。摸牌阶段被跳过的角色获得敌人的手牌。
local function qiaobianMove(ai)
  for _, a in ipairs(ai.room.alive_players) do
    if ai:isEnemy(a) then
      for _, b in ipairs(ai.room.alive_players) do
        if ai:isFriend(b) and a:canMoveCardsInBoardTo(b, "e") and not b:canMoveCardsInBoardTo(a, "e") then
          return { a, b }
        end
      end
    end
  end
end
qiaobian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local targets = ai:getEnabledTargets()
    if prompt:startsWith("#tj010__qiaobian-prey") then
      local ret = {}
      for _, p in ipairs(targets) do
        if ai:isEnemy(p) and #ret < 2 then table.insert(ret, p) end
      end
      return ret, 1
    end
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
qiaobian:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local to = tonumber(parts[3] or "") and ai.room:getPlayerById(tonumber(parts[3]))
    local phase = parts[4] or ""
    if not to then return {}, 0 end
    local want = false
    if ai:isEnemy(to) then
      want = phase == "phase_play"
    else
      want = (phase == "phase_judge" and #to:getCardIds("j") > 0) or
        (phase == "phase_discard" and to:getHandcardNum() > to:getMaxCards() + 1)
    end
    if not want then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})
qiaobian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "choose_players_to_move_card_in_board" then
      local plan = qiaobianMove(ai)
      if plan then return { {}, plan }, 1 end
      return nil
    end
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    return nil
  end,
})

return qiaobian
