-- General: 谋徐盛 (tj212__mouxusheng)
-- Skill: 勤强 (tj212__qinqiang)
-- adapted from tenyear/pkg/tenyear_mou/skills/qinqiang.lua (GPL-3.0)
local tj212__qinqiang = fk.CreateSkill {
  name = "tj212__qinqiang",
  max_branches_use_time = {
    ["damage"] = {
      [Player.HistoryTurn] = 1
    },
    ["draw"] = {
      [Player.HistoryTurn] = 1
    },
  },
}

Fk:loadTranslationTable {
  ["tj212__qinqiang"] = "勤强",
  [":tj212__qinqiang"] = "每回合1选项和2选项各限一次，你使用手牌时，可秘密选择一项：1.令此牌伤害+X；2.摸X张牌（X为你本回合此前与此牌连续使用同颜色的牌数）；3.无事发生。",

  ["#tj212__qinqiang-choice"] = "勤强：你可以选择一项",
  ["tj212__qinqiang_damage"] = "此牌伤害+%arg",
  ["tj212__qinqiang_draw"] = "摸%arg张牌",
}

--- X: cards of the same colour you used this turn right before this one, with no other-colour use in between.
--- (The official version's `return true` does not stop getEventsByRule, so it counted every same-colour use this
--- turn; games 2026-12-13 fixed to count the consecutive streak only, as the card text says.)
local function countStreak(player, data)
  local n, broken = 0, false
  player.room.logic:getEventsByRule(GameEvent.UseCard, 999, function(e)
    local use = e.data
    if broken or use.from ~= player then return false end
    if use.card.color == data.card.color then
      n = n + 1
    else
      broken = true
    end
    return false
  end, nil, Player.HistoryTurn)
  return n - 1  -- the current use is already recorded
end

tj212__qinqiang:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj212__qinqiang.name) and
        data:isUsingHandcard(player) and player:usedSkillTimes(tj212__qinqiang.name, Player.HistoryTurn) < 2 then
      local n = 0
      n = countStreak(player, data)
      if n > 0 then
        if data.card.is_damage_card then
          return true
        else
          return tj212__qinqiang:withinBranchTimesLimit(player, "draw", Player.HistoryTurn)
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    n = countStreak(player, data)
    local all_choices = { "tj212__qinqiang_damage:::" .. n, "tj212__qinqiang_draw:::" .. n }
    local choices = table.simpleClone(all_choices)
    if not tj212__qinqiang:withinBranchTimesLimit(player, "draw", Player.HistoryTurn) then
      table.remove(choices, 2)
    end
    if not data.card.is_damage_card or not tj212__qinqiang:withinBranchTimesLimit(player, "damage", Player.HistoryTurn) then
      table.remove(choices, 1)
    end
    local choice = room:askToChoice(player, {
      skill_name = tj212__qinqiang.name,
      prompt = "#tj212__qinqiang-choice",
      choices = choices,
      all_choices = all_choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice, n = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    local n = event:getCostData(self).n
    if choice:startsWith("tj212__qinqiang_damage") then
      player:addSkillBranchUseHistory(tj212__qinqiang.name, "damage", 1)
      data.additionalDamage = (data.additionalDamage or 0) + n
    else
      player:addSkillBranchUseHistory(tj212__qinqiang.name, "draw", 1)
      player:drawCards(n, tj212__qinqiang.name)
    end
  end,
})

-- AI：伤害牌的目标全是敌人时选伤害+X；否则能摸牌就摸牌，都不行就取消。
tj212__qinqiang:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local dmg = table.find(choices, function(c) return c:startsWith("tj212__qinqiang_damage") end)
    local draw = table.find(choices, function(c) return c:startsWith("tj212__qinqiang_draw") end)
    if dmg then
      local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      local tos = e and e.data.tos or {}
      if #tos > 0 and table.every(tos, function(p) return ai:isEnemy(p) end) then
        return { dmg }, 1
      end
    end
    if draw then return { draw }, 1 end
    return { "Cancel" }, 0
  end,
})

return tj212__qinqiang
