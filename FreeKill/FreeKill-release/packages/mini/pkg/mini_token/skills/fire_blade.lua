
local skill = fk.CreateSkill {
  name = "#fire_blade_skill",
  attached_equip = "fire_blade",
}

skill:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card and data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#fire_blade-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = data.to,
      damage = 1,
      damageType = fk.FireDamage,
      skillName = skill.name,
    }
  end,
})

return skill
