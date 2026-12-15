local advance_west = fk.CreateSkill({
  name = "advance_west",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["advance_west"] = "Advance West",
  [":advance_west"] = "<em><b>Passive</b></em>: Draw Phase, the number of cards you draw is increased by X "..
  "(where X is half the number of Mount in play, rounded up).",
}

advance_west:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(advance_west.name) and
      table.find(player.room.alive_players, function (p)
        return #p:getEquipments(Card.SubtypeDefensiveRide) > 0 or #p:getEquipments(Card.SubtypeOffensiveRide) > 0
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, p in ipairs(room:getAlivePlayers()) do
      n = n + #p:getEquipments(Card.SubtypeDefensiveRide) + #p:getEquipments(Card.SubtypeOffensiveRide)
    end
    data.n = data.n + (n + 1) // 2
  end,
})

return advance_west
