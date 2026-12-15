
local paoxiao = fk.CreateSkill{
  name = "wzzz2__paoxiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz2__paoxiao"] = "咆哮",
  [":wzzz2__paoxiao"] = "锁定技，你使用【杀】无次数限制，每回合你使用第二张【杀】时，摸一张牌。",

  ["$wzzz2__paoxiao"] = "哼！",
}

paoxiao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return player:hasSkill(paoxiao.name) and card and card.trueName == "slash"
  end,
})

paoxiao:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(paoxiao.name) and
      data.card.trueName == "slash" then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 2, function (e)
        local use = e.data
        return use.card.trueName == "slash" and use.from == player
      end, Player.HistoryTurn)
      return #use_events == 2 and use_events[2].data == data
    end
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, paoxiao.name)
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(paoxiao.name) and
      data.card.trueName == "slash" and player:usedCardTimes("slash") > 1
  end,
  on_refresh = function(self, event, target, player, data)
    player:broadcastSkillInvoke(paoxiao.name)
    player.room:notifySkillInvoked(player, paoxiao.name, "offensive")
  end,
})

return paoxiao
