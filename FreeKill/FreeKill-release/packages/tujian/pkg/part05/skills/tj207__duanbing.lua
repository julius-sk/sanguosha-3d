-- 谋丁奉 (tj207__moudingfeng) / 短兵 (tj207__duanbing)
-- adapted from sp/pkg/sp/skills/duanbing.lua (FreeKill community package, GPL-3.0); judgement part original

local tj207__duanbing = fk.CreateSkill {
  name = "tj207__duanbing",
}

Fk:loadTranslationTable{
  ["tj207__duanbing"] = "短兵",
  [":tj207__duanbing"] = "你使用即时牌指定唯一目标时，你可以额外选择任意名距离为1的角色为目标，并令此牌的其中一个目标进行一次判定，若判定牌与此牌同色，此牌对其额外结算一次。",

  ["#tj207__duanbing-invoke"] = "短兵：你可以为%arg额外选择任意名距离为1的角色为目标，并令其中一个目标判定",
  ["#tj207__duanbing-choose"] = "短兵：为%arg额外选择任意名距离为1的角色为目标（可不选）",
  ["#tj207__duanbing-judge"] = "短兵：令%arg的一个目标进行判定，若判定牌与此牌同色，此牌对其额外结算一次",
}

tj207__duanbing:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj207__duanbing.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      #data.tos == 1
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj207__duanbing.name,
      prompt = "#tj207__duanbing-invoke:::" .. data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data:getExtraTargets(), function(p)
      return player:distanceTo(p) == 1
    end)
    if #targets > 0 then
      local tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = #targets,
        prompt = "#tj207__duanbing-choose:::" .. data.card:toLogString(),
        skill_name = tj207__duanbing.name,
        cancelable = true,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        data:addTarget(tos)
      end
    end
    local all = table.filter(data.tos, function(p) return not p.dead end)
    if #all == 0 then return end
    local to = all[1]
    if #all > 1 then
      local chosen = room:askToChoosePlayers(player, {
        targets = all,
        min_num = 1,
        max_num = 1,
        prompt = "#tj207__duanbing-judge:::" .. data.card:toLogString(),
        skill_name = tj207__duanbing.name,
        cancelable = false,
      })
      if #chosen > 0 then to = chosen[1] end
    end
    local judge = {
      who = to,
      reason = tj207__duanbing.name,
      pattern = ".",
    }
    room:judge(judge)
    if judge.card and data.card.color ~= Card.NoColor and judge.card.color == data.card.color then
      data:changeEffectTimes(to, 1)
    end
  end,
})

local function currentUse(ai)
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
  return e and e.data
end

-- AI：唯一目标是敌人时发动（加的目标也只选敌人）
tj207__duanbing:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local use = currentUse(ai)
    return use ~= nil and use.tos ~= nil and use.tos[1] ~= nil and ai:isEnemy(use.tos[1])
  end,
})

-- AI：额外目标选所有敌人；判定目标选一名敌人（优先原目标）
tj207__duanbing:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):find("judge") then
      local use = currentUse(ai)
      local first = use and use.tos and use.tos[1]
      if first and table.contains(targets, first) and ai:isEnemy(first) then return { first }, 1 end
      local p = table.find(targets, function(t) return ai:isEnemy(t) end) or targets[1]
      return { p }, 1
    end
    return table.filter(targets, function(p) return ai:isEnemy(p) end), 1
  end,
})

return tj207__duanbing
