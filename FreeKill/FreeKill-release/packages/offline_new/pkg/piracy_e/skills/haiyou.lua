local haiyou = fk.CreateSkill {
  name = "mhsj__haiyou",
}

Fk:loadTranslationTable{
  ["mhsj__haiyou"] = "海佑",
  [":mhsj__haiyou"] = "当闪耀战姬成为牌的目标时，你可以消耗1点魔力令之无效。",

  ["#mhsj__haiyou-invoke"] = "海佑：是否消耗1点魔力，令此%arg无效？",
}

local U = require "packages.offline_new.ofl_util"

haiyou:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(haiyou.name) and
      (target.general:startsWith("mhsj2__") or target.deputyGeneral:startsWith("mhsj2__")) and
      player:getMark("@!mhsj_energy") > 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = haiyou.name,
      data = data,
      prompt = "#mhsj__haiyou-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    U.costEnergy(player, 1, "mhsj")
    data.use:setNullified()
  end,
})

return haiyou
