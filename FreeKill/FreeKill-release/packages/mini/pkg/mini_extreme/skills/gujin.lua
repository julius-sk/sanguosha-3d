local gujin = fk.CreateSkill {
  name = "mini__gujin",
  tags = { Skill.Compulsory },
  related_skills = { "miaoji" },
}

Fk:loadTranslationTable{
  ["mini__gujin"] = "鼓进",
  [":mini__gujin"] = "锁定技，每名角色的回合结束时，若本回合你未成为过其他角色使用牌的目标，你获得2点<a href='mini_moulue'>谋略值</a>；" ..
  "当你抵消其他角色对你使用的【杀】后，你获得2点<a href='mini_moulue'>谋略值</a>。",

  ["$mini__gujin1"] = "雍凉不日皆归我有，诸君犹作壁上观乎？",
  ["$mini__gujin2"] = "今提兵进驻芒水，邓艾何敢直撄我锋？",
}

local miniUtil = require "packages.mini.mini_util"

gujin:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(gujin.name) and
      player:getMark("@mini_moulue") < 5 and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from ~= player and table.contains(use.tos, player)
      end, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    miniUtil.handleMoulue(player, 2)
  end,
})

gujin:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return
      target ~= player and
      player:hasSkill(gujin.name) and
      data.card.trueName == "slash" and
      data.to == player and
      player:getMark("@mini_moulue") < 5
  end,
  on_use = function(self, event, target, player, data)
    miniUtil.handleMoulue(player, 2)
  end,
})

return gujin
