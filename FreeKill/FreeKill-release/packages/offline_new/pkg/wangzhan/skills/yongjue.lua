
local yongjue = fk.CreateSkill {
  name = "wzzz__yongjue",
}

Fk:loadTranslationTable{
  ["wzzz__yongjue"] = "勇决",
  [":wzzz__yongjue"] = "当你于出牌阶段使用第一张【杀】时，你可以选择一项：1.此【杀】结算结束后，你获得之；2.令此【杀】不计入使用次数。",

  ["wzzz__yongjue_time"] = "此【杀】不计次数",
  ["wzzz__yongjue_prey"] = "获得%arg",

  ["$wzzz__yongjue1"] = "能救一个是一个！",
  ["$wzzz__yongjue2"] = "扶幼主，成霸业！",
}

yongjue:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(yongjue.name) and
      player.phase == Player.Play and data.card.trueName == "slash" and
      player:usedSkillTimes(yongjue.name, Player.HistoryPhase) == 0 then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from == player and use.card.trueName == "slash"
      end, Player.HistoryPhase)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "wzzz__yongjue_time", "wzzz__yongjue_prey:::"..data.card:toLogString() },
      skill_name = yongjue.name,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "wzzz__yongjue_time" then
      if not data.extraUse then
        data.extraUse = true
        player:addCardUseHistory(data.card.trueName, -1)
      end
    else
      data.extra_data = data.extra_data or {}
      data.extra_data.wzzz__yongjue = player
    end
  end,
})

yongjue:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return data.extra_data and data.extra_data.wzzz__yongjue == player and
      not player.dead and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function (self, event, target, player, data)
    player.room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, yongjue.name, nil, true, player)
  end,
})

return yongjue
