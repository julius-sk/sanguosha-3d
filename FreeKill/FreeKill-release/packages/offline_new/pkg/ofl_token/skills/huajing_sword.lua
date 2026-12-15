local skill = fk.CreateSkill {
  name = "#huajing_e_sword_skill",
  tags = { Skill.Compulsory },
  attached_equip = "huajing_e_sword",
}

skill:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card.trueName == "slash" and not data.to:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToChooseCards(player, {
      target = data.to,
      min = 2,
      max = 2,
      flag = "h",
      skill_name = skill.name,
      prompt = "#huajing_e_sword-discard::"..data.to.id,
    })
    room:throwCard(cards, skill.name, data.to, player)
  end,
})

return skill
