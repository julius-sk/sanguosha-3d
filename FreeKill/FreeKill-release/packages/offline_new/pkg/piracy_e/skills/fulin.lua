
local fulin = fk.CreateSkill {
  name = "ofl__fulin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__fulin"] = "腹鳞",
  [":ofl__fulin"] = "锁定技，你的手牌上限+X（X为你本回合获得的牌数）。",

  ["$ofl__fulin1"] = "",
  ["$ofl__fulin2"] = ""
}

fulin:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(fulin.name) then
      return player:getMark("ofl__fuli-turn")
    end
  end,
})

fulin:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(fulin.name, true) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        room:addPlayerMark(player, "ofl__fuli-turn", #move.moveInfo)
      end
    end
  end,
})

fulin:addAcquireEffect(function (self, player, is_start, src)
  if not is_start then
    local room = player.room
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          room:addPlayerMark(player, "ofl__fuli-turn", #move.moveInfo)
        end
      end
    end, Player.HistoryTurn)
  end
end)

return fulin
