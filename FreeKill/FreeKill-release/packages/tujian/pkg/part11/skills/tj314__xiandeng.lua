-- General: 军麹义 (tj314__junquyi) / Skill: 先登 (tj314__xiandeng)  -- original
local S = require "packages.tujian.pkg.summon_util"

local xiandeng = fk.CreateSkill {
  name = "tj314__xiandeng",
}

Fk:loadTranslationTable{
  ["tj314__xiandeng"] = "先登",
  [":tj314__xiandeng"] = "召唤技，游戏开始时，你可以在场上你指定的位置召唤1个“先登死士”单位，体力2，计入座次和距离计算，无回合且立刻弃置获得的牌，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。“先登死士”单位拥有技能“折蹄”。你的回合结束时，若你的体力值大于1，你可以失去一点体力，发动“先登”的召唤效果。",
  ["#tj314__xiandeng-summon"] = "先登：你可以召唤“先登死士”（选择一名角色，单位出现在其下家）",
  ["#tj314__xiandeng-again"] = "先登：你可以失去1点体力，再召唤一个“先登死士”",
}

S.summoners[xiandeng.name] = function(player)
  local pos = S.askPosition(player, xiandeng.name, "#tj314__xiandeng-summon", true)
  if not pos then return nil end
  local unit = S.summon(player, "tj314__xiandengsishi", { after = pos, hp = 2, maxHp = 2 })
  if not unit then S.fullLog(player) end
  return unit
end

xiandeng:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiandeng.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, xiandeng.name)
  end,
})

xiandeng:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiandeng.name) and player.hp > 1 and S.canSummon(player.room)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = xiandeng.name, prompt = "#tj314__xiandeng-again" })
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, xiandeng.name)
    S.resummon(player, xiandeng.name)
  end,
})

-- AI：召唤位置用固定规则——选自己（死士坐在自己下家）。回合结束再召唤：失去体力后仍有至少 2 点才发动。
xiandeng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return { ai.player }, 1
  end,
})
xiandeng:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return ai.player.hp >= 3
  end,
})

return xiandeng
