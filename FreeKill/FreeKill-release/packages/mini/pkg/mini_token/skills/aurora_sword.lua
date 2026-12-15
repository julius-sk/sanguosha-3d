
local skill = fk.CreateSkill {
  name = "#aurora_sword_skill",
  attached_equip = "aurora_sword",
}

skill:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card and data.card.trueName == "slash" and not data.to:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#aurora_sword-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.to,
      flag = "he",
      skill_name = skill.name,
    })
    room:throwCard(id, skill.name, data.to, player)
    if not player.dead then
      player:drawCards(1, skill.name)
    end
  end,
})

return skill
