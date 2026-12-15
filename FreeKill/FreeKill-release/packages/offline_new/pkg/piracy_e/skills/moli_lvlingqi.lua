local moli = fk.CreateSkill {
  name = "lvlingqi__moli",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["lvlingqi__moli"] = "魔力",
  [":lvlingqi__moli"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时或当你造成1点伤害时，你获得1点魔力；准备阶段，你进行吟唱并变身。",

  ["#lvlingqi__moli-invoke"] = "是否要变身为 闪耀战姬·吕玲绮？",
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
    player.room:addPlayerMark(player, "@!mhsj_energy", math.min(data.damage, 5 - player:getMark("@!mhsj_energy")))
  end,
})

moli:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moli.name) and player.phase == Player.Start and
      player:getMark("@!mhsj_energy") >= 5 and
      (player.general == "mhsj__lvlingqi" or player.deputyGeneral == "mhsj__lvlingqi")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = moli.name,
      data = data,
      prompt = "#lvlingqi__moli-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "lvlingqi", "mhsj")
  end,
})

return moli
