
local yichix = fk.CreateSkill {
  name = "yichix",
}

Fk:loadTranslationTable{
  ["yichix"] = "义驰",
  [":yichix"] = "摸牌阶段结束时，你可以令一名其他角色回复1点体力。",

  ["#yichix-choose"] = "义驰：你可以令一名其他角色回复1点体力",
}

yichix:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yichix.name) and player.phase == Player.Draw and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:isWounded()
      end)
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
      skill_name = yichix.name,
      cancelable = true,
      prompt = "#yichix-choose",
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
      skillName = yichix.name,
    }
  end,
})

return yichix
