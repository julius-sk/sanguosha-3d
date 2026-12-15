local gladiator = fk.CreateSkill({
  name = "gladiator",
})

Fk:loadTranslationTable{
  ["gladiator"] = "Gladiator",
  [":gladiator"] = "After a damage card deals no damage to you, you may draw 1 card, then you may use an [Attack] "..
  "without distance limit on that user.",

  ["#gladiator-slash"] = "Gladiator: You may use an [Attack] on %dest",
}

gladiator:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(gladiator.name) and
      data.card.is_damage_card and table.contains(data.tos, player) and
      not (data.damageDealt and data.damageDealt[player])
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, gladiator.name)
    if player.dead or target.dead or target == player then return end
    local use = room:askToUseCard(player, {
      skill_name = gladiator.name,
      pattern = "slash",
      prompt = "#gladiator-slash::"..target.id,
      extra_data = {
        exclusive_targets = {target.id},
        bypass_distances = true,
        bypass_times = true,
      }
    })
    if use then
      use.extraUse = true
      room:useCard(use)
    end
  end,
})

return gladiator
