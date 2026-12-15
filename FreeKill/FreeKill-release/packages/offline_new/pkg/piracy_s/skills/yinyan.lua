
local yinyan = fk.CreateSkill {
  name = "ofl__yinyan",
}

Fk:loadTranslationTable{
  ["ofl__yinyan"] = "引焰",
  [":ofl__yinyan"] = "当一名角色受到属性伤害时，你可以将此伤害转移给你，然后你可以将此伤害调整至任意不大于4的值并摸等量张牌。",

  ["#ofl__yinyan-invoke"] = "引焰：你可以将 %dest 受到的伤害转移给你",
  ["#ofl__yinyan-choice"] = "引焰：你可以将此伤害改为1~4，摸等量张牌",
}

yinyan:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(yinyan.name) and
      data.damageType ~= fk.NormalDamage
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yinyan.name,
      prompt = "#ofl__yinyan-invoke::"..target.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.damage
    data:preventDamage()
    local num = room:askToNumber(player, {
      skill_name = yinyan.name,
      prompt = "#ofl__yinyan-choice",
      min = 1,
      max = 4,
      cancelable = true,
    })
    if num then
      n = num
      player:drawCards(n, yinyan.name)
    end
    if not player.dead then
      room:damage{
        from = data.from,
        to = player,
        damage = n,
        damageType = data.damageType,
        skillName = data.skillName,
        chain = data.chain,
        card = data.card,
      }
    end
  end,
})

return yinyan
