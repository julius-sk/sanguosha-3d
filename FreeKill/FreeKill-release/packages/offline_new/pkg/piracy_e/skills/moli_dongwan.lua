local moli = fk.CreateSkill {
  name = "dongwan__moli",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["dongwan__moli"] = "魔力",
  [":dongwan__moli"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时或当你于摸牌阶段外获得牌后，你获得1点魔力；"..
  "结束阶段，你进行吟唱并变身。",

  ["#dongwan__moli-invoke"] = "是否要变身为 闪耀战姬·董绾？",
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

moli:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(moli.name) and player:getMark("@!mhsj_energy") < 5 then
      for _, move in ipairs(data) do
        if move.to and move.to == player and move.toArea == Player.Hand and player.phase ~= Player.Draw then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mhsj_energy", 1)
  end,
})

moli:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moli.name) and player.phase == Player.Finish and
      player:getMark("@!mhsj_energy") >= 5 and
      (player.general == "mhsj__dongwan" or player.deputyGeneral == "mhsj__dongwan")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = moli.name,
      data = data,
      prompt = "#dongwan__moli-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "dongwan", "mhsj")
  end,
})

return moli
