
local shishoul = fk.CreateSkill {
  name = "ofl__shishoul",
}

Fk:loadTranslationTable{
  ["ofl__shishoul"] = "侍守",
  [":ofl__shishoul"] = "一名角色的结束阶段，若你于此回合造成或受到过伤害，你可以令一名与你势力相同的角色获得1点护甲。",

  ["#ofl__shishoul-choose"] = "侍守：你可以令一名势力相同的角色获得1点护甲",
}

shishoul:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and target:hasSkill(shishoul.name) and player.phase == Player.Finish and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player or e.data.to == player
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return p.kingdom == player.kingdom
    end)
    local to = player.room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl__shishoul-choose",
      skill_name = shishoul.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:changeShield(event:getCostData(self).tos[1], 1)
  end,
})

return shishoul
