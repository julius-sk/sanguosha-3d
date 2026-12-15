
local suanlve = fk.CreateSkill {
  name = "mini_suanlve",
  related_skills = { "miaoji" },
}

Fk:loadTranslationTable{
  ["mini_suanlve"] = "算略",
  [":mini_suanlve"] = "游戏开始时，你获得3点<a href='mini_moulue'>谋略值</a>。每个回合结束时，你获得X点谋略值（X为你本回合使用牌的类别数）。",

  ["$mini_suanlve1"] = "敌我之人，皆可为我所欲。",
  ["$mini_suanlve2"] = "谋，无主则困；事，无备则废。",
}

local miniUtil = require "packages.mini.mini_util"

suanlve:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(suanlve.name) and player:getMark("@mini_moulue") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    miniUtil.handleMoulue(player, 3)
  end,
})

suanlve:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(suanlve.name) and player:getMark("@mini_moulue") < 5 and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        return e.data.from == player
      end, Player.HistoryTurn) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cardTypes = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if use.from == player then
        table.insertIfNeed(cardTypes, use.card.type)
      end
    end, Player.HistoryTurn)
    miniUtil.handleMoulue(player, #cardTypes)
  end,
})

return suanlve
