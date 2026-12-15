local xuneng = fk.CreateSkill {
  name = "zhaoyun__xuneng",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["zhaoyun__xuneng"] = "蓄能",
  [":zhaoyun__xuneng"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时、每轮结束时、当你造成或受到伤害时，你获得1点能量；"..
  "结束阶段，你进行同频并变身。",
  ["#zhaoyun__xuneng-invoke"] = "是否要变身为 未来战士·赵云？",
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

xuneng:addEffect(fk.RoundEnd, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xuneng.name) and player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuneng.name) and
      player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.DamageInflicted, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuneng.name) and
      player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuneng.name) and player.phase == Player.Finish and
      player:getMark("@!mrss_energy") >= 5 and
      (player.general == "mrss__zhaoyun" or player.deputyGeneral == "mrss__zhaoyun")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xuneng.name,
      data = data,
      prompt = "#zhaoyun__xuneng-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "zhaoyun", "mrss")
  end,
})

return xuneng
