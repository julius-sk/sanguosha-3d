local central_authority = fk.CreateSkill {
  name = "central_authority",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["central_authority"] = "Central Authority",
  [":central_authority"] = "<em><b>Lord, Passive</b></em>: At the start of another Western characters' turn, "..
  "you recover 1 HP and draw 1 card.",
}

central_authority:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target ~= player and target.kingdom == "west" and player:hasSkill(central_authority.name)
  end,
  on_use = function (self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = central_authority.name,
    }
    if not player.dead then
      player:drawCards(1, central_authority.name)
    end
  end,
})

return central_authority
