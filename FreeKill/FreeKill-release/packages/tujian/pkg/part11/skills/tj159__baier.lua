-- General: 军陈到 (tj159__junchendao) / Skill: 白毦 (tj159__baier)  -- original
local S = require "packages.tujian.pkg.summon_util"

local baier = fk.CreateSkill {
  name = "tj159__baier",
}

Fk:loadTranslationTable{
  ["tj159__baier"] = "白毦",
  [":tj159__baier"] = "召唤技，游戏开始时，你可以在场上你指定的位置召唤1个“白毦兵”单位，体力4，计入座次和距离计算，无回合且立刻弃置获得的牌，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。当你的体力值变化后，你可以移动“白毦兵”至任意位置。“白毦兵”拥有技能“暗护”。",
  ["#tj159__baier-summon"] = "白毦：你可以召唤“白毦兵”（选择一名角色，单位出现在其下家）",
  ["#tj159__baier-move"] = "白毦：你可以移动“白毦兵”（选择一名角色，移到其下家）",
}

local UNIT = "tj159__baierbing"

S.summoners[baier.name] = function(player)
  local pos = S.askPosition(player, baier.name, "#tj159__baier-summon", true)
  if not pos then return nil end
  local unit = S.summon(player, UNIT, { after = pos, hp = 4, maxHp = 4 })
  if not unit then S.fullLog(player) end
  return unit
end

baier:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(baier.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, baier.name)
  end,
})

baier:addEffect(fk.HpChanged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baier.name) and #S.unitsOf(player, UNIT) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    for _, unit in ipairs(S.unitsOf(player, UNIT)) do
      if player.dead then break end
      S.askMove(player, unit, baier.name, "#tj159__baier-move")
    end
  end,
})

-- AI：召唤位置用固定规则——选自己（白毦兵坐在自己下家，与自己同一队列，受暗护保护）。
-- 体力变化后的移动：白毦兵不在自己下家时把它移回来，否则不动。
baier:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if table.contains(ai:getEnabledTargets(), ai.player) then return { ai.player }, 1 end
    return {}, 0
  end,
})

return baier
