local moli = fk.CreateSkill {
  name = "ruiji__moli",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["ruiji__moli"] = "魔力",
  [":ruiji__moli"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时或当造成或受到伤害时，你获得1点魔力；"..
  "当你进入濒死状态时或发动〖铃音〗后，你进行吟唱并变身。",

  ["#ruiji__moli-invoke"] = "是否要变身为 闪耀战姬·芮姬？",
}

local U = require "packages.offline_new.ofl_util"

moli:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(moli.name) and player:getMark("@!mhsj_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mhsj_energy", 1)
  end,
})

moli:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moli.name) and
      player:getMark("@!mhsj_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mhsj_energy", 1)
  end,
})

moli:addEffect(fk.DamageInflicted, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moli.name) and
      player:getMark("@!mhsj_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mhsj_energy", 1)
  end,
})

moli:addEffect(fk.EnterDying, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moli.name) and
      player:getMark("@!mhsj_energy") >= 5
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = moli.name,
      data = data,
      prompt = "#ruiji__moli-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "ruiji", "mhsj")
  end,
})

moli:addEffect(fk.AfterSkillEffect, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moli.name) and
      data.skill:getSkeleton().name == "lingyin" and player:getMark("@!mhsj_energy") >= 5
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = moli.name,
      data = data,
      prompt = "#ruiji__moli-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "ruiji", "mhsj")
  end,
})

return moli
