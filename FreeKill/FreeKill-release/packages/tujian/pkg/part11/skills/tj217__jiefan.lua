-- General: 军韩当 (tj217__junhandang) / Skill: 解烦 (tj217__jiefan)  -- original
-- 2026-12-11 牌面已补「你死亡时其死亡」：解烦卫随韩当死亡。
local S = require "packages.tujian.pkg.summon_util"

local jiefan = fk.CreateSkill {
  name = "tj217__jiefan",
}

Fk:loadTranslationTable{
  ["tj217__jiefan"] = "解烦",
  [":tj217__jiefan"] = "召唤技，游戏开始时，你可以在场上你指定的位置召唤1个“解烦卫”单位，体力3，计入座次和距离计算，无回合且立刻弃置获得的牌，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其死亡。“解烦卫”单位拥有技能“烦解”。你每次造成伤害后可以任意改变其座次。你的回合结束时，若你的体力值大于1，你可以减少一点体力上限，发动“解烦”的召唤效果。",
  ["#tj217__jiefan-summon"] = "解烦：你可以召唤“解烦卫”（选择一名角色，单位出现在其下家）",
  ["#tj217__jiefan-move"] = "解烦：你可以移动“解烦卫”（选择一名角色，移到其下家）",
  ["#tj217__jiefan-again"] = "解烦：你可以减少1点体力上限，再召唤一个“解烦卫”",
}

local UNIT = "tj217__jiefanwei"

S.summoners[jiefan.name] = function(player)
  local pos = S.askPosition(player, jiefan.name, "#tj217__jiefan-summon", true)
  if not pos then return nil end
  local unit = S.summon(player, UNIT, { after = pos, hp = 3, maxHp = 3 })
  if not unit then S.fullLog(player) end
  return unit
end

jiefan:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiefan.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, jiefan.name)
  end,
})

jiefan:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiefan.name) and #S.unitsOf(player, UNIT) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    for _, unit in ipairs(S.unitsOf(player, UNIT)) do
      if player.dead then break end
      S.askMove(player, unit, jiefan.name, "#tj217__jiefan-move")
    end
  end,
})

jiefan:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiefan.name) and player.hp > 1 and S.canSummon(player.room)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = jiefan.name, prompt = "#tj217__jiefan-again" })
  end,
  on_use = function(self, event, target, player, data)
    player.room:changeMaxHp(player, -1)
    S.resummon(player, jiefan.name)
  end,
})

-- AI：召唤/移动位置都选自己（解烦卫坐在自己下家，距离 1，自己能用“烦解”）；已在下家时不动。
jiefan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if table.contains(ai:getEnabledTargets(), ai.player) then return { ai.player }, 1 end
    return {}, 0
  end,
})
-- 回合结束减 1 体力上限再召唤：场上没有解烦卫时召唤；已有一个时只在体力 ≥ 4 时再召一个。
jiefan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local n = #S.unitsOf(ai.player, UNIT)
    return n == 0 or (n == 1 and ai.player.hp >= 4)
  end,
})

return jiefan
