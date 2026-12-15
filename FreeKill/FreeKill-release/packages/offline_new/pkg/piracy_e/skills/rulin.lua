local rulin = fk.CreateSkill {
  name = "rulin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["rulin"] = "如麟",
  [":rulin"] = "锁定技，当你造成致命伤害时，防止之并减少受伤角色1点体力上限，然后你加1点体力上限并回复等同于伤害值的体力。"
}

rulin:addEffect(fk.DetermineDamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return target == player and data.damage >= (data.to.hp + data.to.shield) and player:hasSkill(rulin.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local damage = data.damage
    data:preventDamage()
    if data.to:isAlive() then
      room:changeMaxHp(data.to, -1)
    end
    if player.dead then return end
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:recover{
      who = player,
      num = damage,
      skillName = rulin.name,
      recoverBy = player,
    }
  end,
})

return rulin
