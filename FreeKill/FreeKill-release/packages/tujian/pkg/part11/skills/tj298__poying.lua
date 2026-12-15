-- General: 军高顺 (tj298__jungaoshun) / Skill: 破营 (tj298__poying)  -- original
local S = require "packages.tujian.pkg.summon_util"

local poying = fk.CreateSkill {
  name = "tj298__poying",
}

Fk:loadTranslationTable{
  ["tj298__poying"] = "破营",
  [":tj298__poying"] = "召唤技，游戏开始时，你可以在场上你指定的位置召唤1个“陷阵营”单位，体力3，计入座次和距离计算，无回合且立刻弃置获得的牌，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。“陷阵营”单位拥有技能“折戟”。",
  ["#tj298__poying-summon"] = "破营：你可以召唤“陷阵营”（选择一名角色，单位出现在其下家）",
}

S.summoners[poying.name] = function(player)
  local pos = S.askPosition(player, poying.name, "#tj298__poying-summon", true)
  if not pos then return nil end
  local unit = S.summon(player, "tj298__xianzhenying", { after = pos, hp = 3, maxHp = 3 })
  if not unit then S.fullLog(player) end
  return unit
end

poying:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(poying.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, poying.name)
  end,
})

-- AI：召唤位置选自己（陷阵营坐在自己下家，距离 1，“折戟”能覆盖自己的拼点）。
poying:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if table.contains(ai:getEnabledTargets(), ai.player) then return { ai.player }, 1 end
    return {}, 0
  end,
})

return poying
