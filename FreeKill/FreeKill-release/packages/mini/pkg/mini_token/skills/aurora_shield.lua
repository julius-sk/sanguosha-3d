
local skill = fk.CreateSkill {
  name = "#aurora_shield_skill",
  attached_equip = "aurora_shield",
}

skill:addEffect(fk.TargetConfirmed, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card and data.card.trueName == "slash"
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#aurora_shield-invoke::"..data.to.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, skill.name)
    if player.dead then return end
    local current = room:getCurrent()
    if current and not current:isNude() then
      room:doIndicate(player, { current })
      if current == player then
        room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = skill.name,
          cancelable = false,
        })
      else
        local id = room:askToChooseCard(player, {
          target = current,
          flag = "he",
          skill_name = skill.name,
        })
        room:throwCard(id, skill.name, current, player)
      end
    end
  end,
})

return skill
