
local fuqing = fk.CreateSkill {
  name = "ofl__fuqing",
}

Fk:loadTranslationTable{
  ["ofl__fuqing"] = "扶倾",
  [":ofl__fuqing"] = "当你失去牌时，你可以令一名角色回复1点体力。",

  ["#ofl__fuqing-choose"] = "扶倾：你可以令一名角色回复1点体力",
}

fuqing:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(fuqing.name) and
      table.find(player.room.alive_players, function (p)
        return p:isWounded()
      end) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return p:isWounded()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = fuqing.name,
      cancelable = true,
      prompt = "#ofl__fuqing-choose",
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
      skillName = fuqing.name,
    }
  end,
})

return fuqing
