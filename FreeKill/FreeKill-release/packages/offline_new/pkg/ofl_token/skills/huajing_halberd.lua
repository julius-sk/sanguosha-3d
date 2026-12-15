local skill = fk.CreateSkill {
  name = "#huajing_e_halberd_skill",
  tags = { Skill.Compulsory },
  attached_equip = "huajing_e_halberd",
}

skill:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, skill.name)
  end,
})

return skill
