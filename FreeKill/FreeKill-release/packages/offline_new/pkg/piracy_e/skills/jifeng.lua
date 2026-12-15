local jifeng = fk.CreateSkill {
  name = "ofl__jifeng",
}

Fk:loadTranslationTable{
  ["ofl__jifeng"] = "祭风",
  [":ofl__jifeng"] = "当一名角色造成火焰伤害时，你可以令其摸一张牌。",

  ["#ofl__jifeng-invoke"] = "祭风：是否令 %dest 摸一张牌？",
}

jifeng:addEffect(fk.DamageCaused, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jifeng.name) and
      data.damageType == fk.FireDamage and target and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = jifeng.name,
      prompt = "#ofl__jifeng-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    target:drawCards(1, jifeng.name)
  end,
})

return jifeng
