local xuneng = fk.CreateSkill {
  name = "sunshangxiang__xuneng",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["sunshangxiang__xuneng"] = "蓄能",
  [":sunshangxiang__xuneng"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时、你或男性角色回复1点体力后，你获得1点能量；"..
  "准备阶段，你进行同频并变身。",

  ["#sunshangxiang__xuneng-invoke"] = "是否要变身为 未来战士·孙尚香？",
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

xuneng:addEffect(fk.HpRecover, {
  can_trigger = function(self, event, target, player, data)
    return (target == player or target:isMale()) and player:hasSkill(xuneng.name) and
      player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", math.min(data.num, 5 - player:getMark("@!mrss_energy")))
  end,
})

xuneng:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuneng.name) and player.phase == Player.Start and
      player:getMark("@!mrss_energy") >= 5 and
      (player.general == "mrss__sunshangxiang" or player.deputyGeneral == "mrss__sunshangxiang")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xuneng.name,
      data = data,
      prompt = "#sunshangxiang__xuneng-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "sunshangxiang", "mrss")
  end,
})

return xuneng
