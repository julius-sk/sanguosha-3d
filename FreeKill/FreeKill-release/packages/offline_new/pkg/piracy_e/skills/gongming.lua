local gongming = fk.CreateSkill{
  name = "mhsj__gongming",
}

Fk:loadTranslationTable{
  ["mhsj__gongming"] = "共鸣",
  [":mhsj__gongming"] = "当你消耗1点魔力或失去1点体力后，你可以令闪耀战姬各摸X张牌（X为你本次变身期间发动此技能次数）。",

  ["#mhsj__gongming-invoke"] = "共鸣：是否令闪耀战姬各摸%arg张牌？",
}

local U = require "packages.offline_new.ofl_util"

local spec = {
  anim_type = "drawcard",
  trigger_times = function(self, event, target, player, data)
    return data.num
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = gongming.name,
      prompt = "#mhsj__gongming-invoke:::"..(player:getMark(gongming.name) + 1),
    }) then
      local tos = table.filter(room:getAlivePlayers(), function (p)
        return p.general:startsWith("mhsj2__") or p.deputyGeneral:startsWith("mhsj2__")
      end)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, gongming.name, 1)
    local n = player:getMark(gongming.name)
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead and (p.general:startsWith("mhsj2__") or p.deputyGeneral:startsWith("mhsj2__")) then
        p:drawCards(n, gongming.name)
      end
    end
  end,
}

gongming:addEffect(fk.HpLost, spec)
gongming:addEffect(U.AfterEnergyCost, spec)

gongming:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, gongming.name, 0)
end)

return gongming
