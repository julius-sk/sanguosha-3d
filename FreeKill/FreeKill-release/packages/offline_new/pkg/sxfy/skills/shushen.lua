local shushen = fk.CreateSkill {
  name = "sxfy__shushen",
}

Fk:loadTranslationTable{
  ["sxfy__shushen"] = "淑慎",
  [":sxfy__shushen"] = "每回合结束时，若你于此回合获得了三张或更多牌，你可以令一名其他角色回复1点体力。",

  ["#sxfy__shushen-choose"] = "淑慎：你可以令一名其他角色回复1点体力",
}

shushen:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shushen.name) then
      local n = 0
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.to == player and move.toArea == Card.PlayerHand then
            n = n + #move.moveInfo
          end
        end
        return n > 2
      end, Player.HistoryTurn)
      return n > 2 and table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:isWounded()
      end)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:isWounded()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = shushen.name,
      cancelable = true,
      prompt = "#sxfy__shushen-choose",
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = event:getCostData(self).tos[1],
      num = 1,
      recoverBy = player,
      skillName = shushen.name,
    }
  end,
})

return shushen
