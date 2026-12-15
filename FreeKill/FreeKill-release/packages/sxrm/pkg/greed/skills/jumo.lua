
local jumo = fk.CreateSkill({
  name = "jumo",
  tags = { Skill.Compulsory, Skill.Charge },
})

Fk:loadTranslationTable{
  ["jumo"] = "拘魔",
  [":jumo"] = "锁定技，蓄力技（2/2），回合开始时，消耗2点蓄力点将本回合出牌和弃牌阶段改为摸牌阶段。",
}

local U = require "packages.utility.utility"

jumo:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jumo.name) and
      player:getMark("skill_charge") >= 2
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "jumo-turn", 1)
    U.skillCharged(player, -2)
  end,
})

jumo:addEffect(fk.EventPhaseChanging, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("jumo-turn") > 0 and
      table.contains({ Player.Play, Player.Discard }, data.phase)
  end,
  on_refresh = function (self, event, target, player, data)
    data.phase = Player.Draw
  end,
})

jumo:addAcquireEffect(function (self, player)
  U.skillCharged(player, 2, 2)
end)

jumo:addLoseEffect(function (self, player)
  U.skillCharged(player, -2, -2)
end)

return jumo
