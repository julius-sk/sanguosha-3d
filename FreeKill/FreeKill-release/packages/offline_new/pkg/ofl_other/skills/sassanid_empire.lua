local sassanid_empire = fk.CreateSkill({
  name = "sassanid_empire",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["sassanid_empire"] = "Sassanid Empire",
  [":sassanid_empire"] = "<em><b>Passive</b></em>: At the start of the game, draw 1 card for each Western character on the battlefield.",
}

sassanid_empire:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(sassanid_empire.name) and
    table.find(player.room.alive_players, function (p)
      return p.kingdom == "west"
    end)
  end,
  on_use = function (self, event, target, player, data)
    local n = #table.filter(player.room.alive_players, function (p)
      return p.kingdom == "west"
    end)
    player:drawCards(n, sassanid_empire.name)
  end,
})

return sassanid_empire
