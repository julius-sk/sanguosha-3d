
local skill = fk.CreateSkill {
  name = "#emperor_halberd_skill",
  tags = { Skill.Compulsory },
  attached_equip = "emperor_halberd",
}

skill:addEffect("targetmod", {
  bypass_times = function (self, player, s, scope, card, to)
    return player:hasSkill(skill.name) and card and
      table.contains(player:getTableMark("@[suits]mini__tianxing-round"), card.suit)
  end,
})

skill:addEffect("prohibit", {
  is_prohibited = function (self, from, to, card)
    return to and to:hasSkill(skill.name) and from and from ~= to and card and
      table.contains(to:getTableMark("@[suits]mini__tianxing-round"), card.suit)
  end,
})

return skill
