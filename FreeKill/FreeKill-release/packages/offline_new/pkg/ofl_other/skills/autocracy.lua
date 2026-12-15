local autocracy = fk.CreateSkill {
  name = "autocracy",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["autocracy"] = "Autocracy",
  [":autocracy"] = "<em><b>Passive</b></em>: During your turn, there is no usage limit when a card is used by you, "..
  "other characters cannot play cards and all their non-Passive skills are disabled.",

  ["$autocracy"] = "Please give me a piece of pie.",
}

-- audio
autocracy:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(autocracy.name)
  end,
  on_refresh = function(_, _, _, player)
    local room = player.room
    player:broadcastSkillInvoke(autocracy.name)
    room:notifySkillInvoked(player, autocracy.name, "offensive", room:getOtherPlayers(player))
    room:doIndicate(player, room:getOtherPlayers(player))
  end,
})

autocracy:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return player:hasSkill(autocracy.name) and Fk:currentRoom():getCurrent() == player and card
  end,
  bypass_distances = function(self, player, skill, card, to)
    return player:hasSkill(autocracy.name) and Fk:currentRoom():getCurrent() == player and card
  end,
})

autocracy:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return Fk:currentRoom():getCurrent() and Fk:currentRoom():getCurrent():hasSkill(autocracy.name) and
      Fk:currentRoom().current ~= player and card
  end,
})

autocracy:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return Fk:currentRoom():getCurrent() and not skill:hasTag(Skill.Compulsory) and
      Fk:currentRoom():getCurrent():hasSkill(autocracy.name) and
      Fk:currentRoom():getCurrent() ~= from and skill:isPlayerSkill(from)
  end,
})

return autocracy
