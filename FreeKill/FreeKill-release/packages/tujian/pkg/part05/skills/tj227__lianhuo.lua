-- General: tj227__cenhun (岑昏)  Skill: 链祸
-- adapted from yj/pkg/yj2016/skills/lianhuo.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：契定技（contract skill：第一次发动后变为必须发动）；你始终处于横置状态。

local lianhuo = fk.CreateSkill {
  name = "tj227__lianhuo",
  tags = { Skill.Contract },
}

Fk:loadTranslationTable{
  ["tj227__lianhuo"] = "链祸",
  [":tj227__lianhuo"] = "契定技，你始终处于横置状态。当你受到火焰伤害时，若你时伤害传导的起点，你可以令此伤害+1。",

  ["#tj227__lianhuo-invoke"] = "链祸：是否令你受到的火焰伤害+1？（发动后此技能变为必须发动）",
}

local function contracted(player)
  return table.contains(player:getTableMark("contracted_skills"), lianhuo.name)
end

lianhuo:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianhuo.name) and
      data.damageType == fk.FireDamage and player.chained and not data.chain
  end,
  on_cost = function(self, event, target, player, data)
    return contracted(player) or player.room:askToSkillInvoke(player, {
      skill_name = lianhuo.name,
      prompt = "#tj227__lianhuo-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "contracted_skills", lianhuo.name)
    data:changeDamage(1)
  end,
})

-- 始终横置：不能被重置
lianhuo:addEffect(fk.BeforeChainStateChange, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianhuo.name) and player.chained
  end,
  on_refresh = function(self, event, target, player, data)
    data.prevented = true
  end,
})

local function chainUp(player)
  if not player.dead and not player.chained then
    player:setChainState(true)
  end
end

lianhuo:addAcquireEffect(function(self, player, is_start)
  chainUp(player)
end)

lianhuo:addEffect(fk.GameStart, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(lianhuo.name) and not player.chained
  end,
  on_refresh = function(self, event, target, player, data)
    chainUp(player)
  end,
})

return lianhuo
