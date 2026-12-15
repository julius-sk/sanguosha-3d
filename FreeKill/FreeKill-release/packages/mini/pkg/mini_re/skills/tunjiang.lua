local tunjiang = fk.CreateSkill{
  name = "mini__tunjiang",
}

Fk:loadTranslationTable{
  ["mini__tunjiang"] = "屯江",
  [":mini__tunjiang"] = "结束阶段，若你于本回合出牌阶段内未使用牌指定过其他角色为目标，你可以摸X张牌（X为存活的其他角色数）。",

  ["$mini__tunjiang1"] = "这有何难？",
  ["$mini__tunjiang2"] = "我要远离这是非之地！",
}

tunjiang:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tunjiang.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0 then
      local turn_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if not turn_event or
        table.find(turn_event.data.phase_table, function(phase)
          return phase.who == player and phase.phase == Player.Play and phase.skipped
        end)
      then
        return true
      end
      local phase_events = player.room.logic:getEventsOfScope(GameEvent.Phase, 999, function (e)
        return e.data.phase == Player.Play
      end, Player.HistoryTurn)
      return #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from and table.find(use.tos, function (p)
          return p ~= player
        end) and
        table.find(phase_events, function (phase)
          return phase.id < e.id and phase.end_id > e.id
        end) ~= nil
      end, Player.HistoryTurn) == 0
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(#player.room:getOtherPlayers(player, false), tunjiang.name)
  end,
})

return tunjiang
