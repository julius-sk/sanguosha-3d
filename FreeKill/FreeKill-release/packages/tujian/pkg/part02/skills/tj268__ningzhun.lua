-- General: 凌烈 (tj268__linglie) / Skill: 凝准 (tj268__ningzhun)
-- adapted from tenyear/pkg/tenyear_huicui/skills/ningzhun.lua (FreeKill community package, GPL-3.0)
local tj268__ningzhun = fk.CreateSkill {
  name = "tj268__ningzhun",
  max_branches_use_time = {
    ["tj268__ningzhun_+1"] = {
      [Player.HistoryTurn] = 1,
    },
    ["tj268__ningzhun_-1"] = {
      [Player.HistoryTurn] = 1,
    },
    ["tj268__ningzhun_move"] = {
      [Player.HistoryTurn] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["tj268__ningzhun"] = "凝准",
  [":tj268__ningzhun"] = "每回合每项限一次，你一回合内每使用两张牌后，你可以选择一项：1. 攻击范围-1；2. 攻击范围+1；3. 移动场上一张牌。然后若本回合你执行了其中两项，此技能视为未发动过。",

  ["tj268__ningzhun_+1"] = "攻击范围+1",
  ["tj268__ningzhun_-1"] = "攻击范围-1",
  ["tj268__ningzhun_move"] = "移动场上一张牌",
  ["@tj268__ningzhun_buff"] = "攻击范围",

}

tj268__ningzhun:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj268__ningzhun.name) and
      data.card.sub_type ~= Card.SubtypeDelayedTrick and
      player:getMark("tj268__ningzhun_used-turn") > 1 and
      (tj268__ningzhun:withinBranchTimesLimit(player, "tj268__ningzhun_+1") or
      tj268__ningzhun:withinBranchTimesLimit(player, "tj268__ningzhun_-1") or
      (tj268__ningzhun:withinBranchTimesLimit(player, "tj268__ningzhun_move") and #player.room:canMoveCardInBoard("ej") > 0))
  end,
  on_cost = function(self, event, target, player, data)
    local choices = {}
    if tj268__ningzhun:withinBranchTimesLimit(player, "tj268__ningzhun_+1") then
      table.insert(choices, "tj268__ningzhun_+1")
    end
    if tj268__ningzhun:withinBranchTimesLimit(player, "tj268__ningzhun_-1") then
      table.insert(choices, "tj268__ningzhun_-1")
    end
    if tj268__ningzhun:withinBranchTimesLimit(player, "tj268__ningzhun_move") and #player.room:canMoveCardInBoard("ej") > 0 then
      table.insert(choices, "tj268__ningzhun_move")
    end

    if #choices == 0 then
      return false
    end

    table.insert(choices, "Cancel")

    local choice = player.room:askToChoice(
      player,
      {
        choices = choices,
        all_choices = { "tj268__ningzhun_+1", "tj268__ningzhun_-1", "tj268__ningzhun_move", "Cancel" },
        skill_name = tj268__ningzhun.name,
      }
    )

    if choice ~= "Cancel" then
      event:setCostData(self, { history_branch = choice })
      player.room:setPlayerMark(player, "tj268__ningzhun_used-turn", 0)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj268__ningzhun.name
    local room = player.room
    local choice = event:getCostData(self).history_branch
    if choice == "tj268__ningzhun_+1" then
      local preTargets = table.filter(room.alive_players, function(p)
        return player:inMyAttackRange(p)
      end)
      room:addPlayerMark(player, "@tj268__ningzhun_buff")
      local targetsInAttackRange = table.filter(room.alive_players, function(p)
        return player:inMyAttackRange(p)
      end)
      if table.find(targetsInAttackRange, function(p)
        return not table.contains(preTargets, p)
      end) then
        player:clearSkillHistory("tj268__shouhu")
      end
      room:setPlayerMark(player, "tj268__shouhu_targets-phase", targetsInAttackRange)
    elseif choice == "tj268__ningzhun_-1" then
      room:setPlayerMark(player, "@tj268__ningzhun_buff", player:getMark("@tj268__ningzhun_buff") - 1)
    else
      local targets = room:askToChooseToMoveCardInBoard(player, {
        skill_name = skillName,
      })

      if #targets > 1 then
        room:askToMoveCardInBoard(
          player,
          {
            target_one = targets[1],
            target_two = targets[2],
            skill_name = skillName,
          }
        )
      end
    end

    local branchesChosen = table.filter({ "tj268__ningzhun_+1", "tj268__ningzhun_-1", "tj268__ningzhun_move" }, function (branch)
      return not tj268__ningzhun:withinBranchTimesLimit(player, branch)
    end)

    if #branchesChosen > 1 then
      player:clearSkillHistory(skillName)
    end
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj268__ningzhun.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "tj268__ningzhun_used-turn")
  end,
})

tj268__ningzhun:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@tj268__ningzhun_buff")
  end,
})

-- AI：有好的移动（敌人装备→己方空栏，或己方判定区的延时锦囊→敌人，且这对角色之间没有会被反向移动的牌）就移动，
-- 否则攻击范围+1；从不选攻击范围-1。
local function ningzhunMovable(ai, a, b)
  local good = false
  for _, id in ipairs(a:getCardIds("ej")) do
    if a:canMoveCardInBoardTo(b, id) then
      local judge = ai.room:getCardArea(id) == Card.PlayerJudge
      if (judge and ai:isFriend(a) and ai:isEnemy(b)) or (not judge and ai:isEnemy(a) and ai:isFriend(b)) then
        good = true
      else
        return false
      end
    end
  end
  return good
end
local function ningzhunPlan(ai)
  local players = ai.room.alive_players
  for _, a in ipairs(players) do
    for _, b in ipairs(players) do
      if a ~= b and ningzhunMovable(ai, a, b) and
        not table.find(b:getCardIds("ej"), function(id) return b:canMoveCardInBoardTo(a, id) end) then
        return { a, b }
      end
    end
  end
end
tj268__ningzhun:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj268__ningzhun_move") and ningzhunPlan(ai) then
      return { "tj268__ningzhun_move" }, 1
    end
    if table.contains(choices, "tj268__ningzhun_+1") then return { "tj268__ningzhun_+1" }, 1 end
    return { "Cancel" }, 0
  end,
})
tj268__ningzhun:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "choose_players_to_move_card_in_board" then
      local plan = ningzhunPlan(ai)
      if plan then return { {}, plan }, 1 end
    end
    return nil
  end,
})

return tj268__ningzhun
