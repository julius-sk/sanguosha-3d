-- General: 军曹纯 (tj044__juncaochun) / Skill: 突骑 (tj044__tuqi)  -- original
local S = require "packages.tujian.pkg.summon_util"

local tuqi = fk.CreateSkill {
  name = "tj044__tuqi",
}

Fk:loadTranslationTable{
  ["tj044__tuqi"] = "突骑",
  [":tj044__tuqi"] = "召唤技，游戏开始时，你在场上随机召唤1个“虎豹骑”单位，体力1，护甲2，计入座次和距离计算，无回合且立刻弃置获得的牌，无法被横置，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。“虎豹骑”拥有技能“冲锋”。每轮开始时，你可以改变“虎豹骑”单位的座次。",
  ["#tj044__tuqi-move"] = "突骑：你可以改变“虎豹骑”的座次（选择一名角色，移到其下家）",
}

local UNIT = "tj044__hubaoqi"

S.summoners[tuqi.name] = function(player)
  local room = player.room
  local unit = S.summon(player, UNIT, { after = table.random(room.alive_players), hp = 1, maxHp = 1, shield = 2 })
  if not unit then S.fullLog(player) end
  return unit
end

tuqi:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tuqi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, tuqi.name)
  end,
})

tuqi:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tuqi.name) and #S.unitsOf(player, UNIT) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    for _, unit in ipairs(S.unitsOf(player, UNIT)) do
      if player.dead then break end
      S.askMove(player, unit, tuqi.name, "#tj044__tuqi-move")
    end
  end,
})

-- 虎豹骑无法被横置
tuqi:addEffect(fk.BeforeChainStateChange, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player.general == UNIT and not player.chained
  end,
  on_refresh = function(self, event, target, player, data)
    data.prevented = true
  end,
})

-- AI（每轮开始移动虎豹骑，选一名角色、坐到其下家）：冲锋会对「下家」视为使用【杀】，
-- 所以选一名友方（优先自己），且其原下家是敌人：移过去后虎豹骑的下家就是这名敌人。没有这样的位置就不动。
tuqi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and ai:isEnemy(p:getNextAlive()) and (not best or p == ai.player) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tuqi
