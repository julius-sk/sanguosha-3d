local yingrui = fk.CreateSkill {
  name = "mini__yingrui",
  related_skills = { "miaoji" },
}

Fk:loadTranslationTable{
  ["mini__yingrui"] = "英锐",
  [":mini__yingrui"] = "摸牌阶段结束时，或当你杀死一名角色后，你获得4点<a href='mini_moulue'>谋略值</a>。",

  ["$mini__yingrui1"] = "有吾筹谋，岂有败战之理？",
  ["$mini__yingrui2"] = "坚铠精械，正为今日之战！"
}

local miniUtil = require "packages.mini.mini_util"

yingrui:addEffect(fk.EventPhaseEnd, {
  can_trigger = function(self, event, target, player, data)
    return
      player == target and
      player.phase == Player.Draw and
      player:hasSkill(yingrui.name) and
      player:getMark("@mini_moulue") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    miniUtil.handleMoulue(player, 4)
  end,
})

yingrui:addEffect(fk.Deathed, {
  can_trigger = function(self, event, target, player, data)
    return
      data.damage and
      data.damage.from == player and
      player:hasSkill(yingrui.name) and
      player:getMark("@mini_moulue") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    miniUtil.handleMoulue(player, 4)
  end,
})

return yingrui
