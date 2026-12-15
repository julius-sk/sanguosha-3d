local liuhe = fk.CreateSkill {
  name = "liuhe",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable {
  ["liuhe"] = "六合",
  [":liuhe"] = "主公技，当一名反贼阵亡后，你可以令一名角色于当前回合结束后执行一个额外回合；当六名反贼阵亡后，你胜利。",

  ["#liuhe-choose"] = "六合：你可以令一名角色于当前回合结束后执行一个额外回合",
}

liuhe:addEffect(fk.Deathed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(liuhe.name) and target.role == "rebel"
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#liuhe-choose",
      skill_name = liuhe.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local current_event = room.logic:getCurrentEvent()
    while current_event.parent do
      if table.contains({ GameEvent.Phase, GameEvent.Turn, GameEvent.Round }, current_event.parent.event) then
        current_event:addCleaner(function()
          to:gainAnExtraTurn(false, liuhe.name)
        end)
        return
      else
        current_event = current_event.parent
      end
    end
  end,

  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(liuhe.name) and
      target.role == "rebel" and
      #player.room.logic:getEventsOfScope(GameEvent.Death, 6, function(e)
        return e.data.who.role == "rebel"
      end, Player.HistoryGame) == 6
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:gameOver({ player })
  end,
})

return liuhe
