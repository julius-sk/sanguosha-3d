-- General: 军麹义 (tj314__junquyi) / Skill: 伏骑 (tj314__fuqi)  -- original
local S = require "packages.tujian.pkg.summon_util"

local fuqi = fk.CreateSkill {
  name = "tj314__fuqi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj314__fuqi"] = "伏骑",
  [":tj314__fuqi"] = "锁定技，你与“先登死士”单位的上家或下家的距离始终视为1，与你距离为2以内的其他角色不能使用或打出牌响应你使用的牌。",
}

fuqi:addEffect("distance", {
  fixed_func = function(self, from, to)
    if from:hasSkill(fuqi.name) and from ~= to then
      for _, unit in ipairs(S.unitsOf(from, "tj314__xiandengsishi")) do
        if unit ~= to and (unit:getNextAlive() == to or unit:getLastAlive() == to) then return 1 end
      end
    end
  end,
})

fuqi:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuqi.name) and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return player:distanceTo(p) <= 2
      end) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.disresponsiveList = data.disresponsiveList or {}
    for _, p in ipairs(player.room:getOtherPlayers(player, false)) do
      if player:distanceTo(p) <= 2 then
        table.insertIfNeed(data.disresponsiveList, p)
      end
    end
  end,
})

return fuqi
