local huajing_e_axe = fk.CreateSkill({
  name = "#huajing_e_axe_skill",
  tags = { Skill.Compulsory },
  attached_equip = "huajing_e_axe",
})

huajing_e_axe:addEffect(fk.CardEffectCancelledOut, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huajing_e_axe.name) and
      data.card.trueName == "slash" and not data.to.dead
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = data.to,
      damage = 1,
      skillName = huajing_e_axe.name,
    }
  end,
})

return huajing_e_axe
