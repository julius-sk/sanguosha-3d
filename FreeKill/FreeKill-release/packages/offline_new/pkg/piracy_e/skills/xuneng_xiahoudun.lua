local xuneng = fk.CreateSkill {
  name = "xiahoudun__xuneng",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["xiahoudun__xuneng"] = "蓄能",
  [":xiahoudun__xuneng"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时、有角色判定或当你发动其他技能时，你获得1点能量；"..
  "准备阶段，你进行同频并变身。",

  ["#xiahoudun__xuneng-invoke"] = "是否要变身为 未来战士·夏侯惇？",
}

local U = require "packages.offline_new.ofl_util"

xuneng:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xuneng.name) and player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.StartJudge, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xuneng.name) and player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.SkillEffect, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuneng.name) and
      data.skill:isPlayerSkill(player) and data.skill:getSkeleton() ~= xuneng and player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuneng.name) and player.phase == Player.Start and
      player:getMark("@!mrss_energy") >= 5 and
      (player.general == "mrss__xiahoudun" or player.deputyGeneral == "mrss__xiahoudun")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xuneng.name,
      data = data,
      prompt = "#xiahoudun__xuneng-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "xiahoudun", "mrss")
  end,
})

return xuneng
