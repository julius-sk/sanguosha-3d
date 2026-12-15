
local skill = fk.CreateSkill {
  name = "#fire_dart_skill",
  attached_equip = "fire_dart",
}

skill:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card.trueName == "slash" and data.isCancellOut and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return player:inMyAttackRange(p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:inMyAttackRange(p)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = skill.name,
      prompt = "#fire_dart-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 1,
      damageType = fk.FireDamage,
      skillName = skill.name,
    }
  end,
})

return skill
