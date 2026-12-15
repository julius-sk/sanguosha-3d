local wd__ciqiu = fk.CreateSkill {
  name = "wd__ciqiu"
}

Fk:loadTranslationTable{
  ['wd__ciqiu'] = '刺酋',
  [':wd__ciqiu'] = '①锁定技，当你使用【杀】对目标造成伤害时，若其未受伤，此伤害+1。<br>②锁定技，当未受伤的角色因受到你使用【杀】造成的伤害而扣减体力至0时，你杀死该角色，然后你失去〖刺酋〗。',
}

wd__ciqiu:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wd__ciqiu.name) and target == player and not data.to:isWounded() and player.room.logic:damageByCardEffect()
  end,
  on_use = function(self, event, target, player, data)
    data.damage = data.damage + 1
  end,
})

wd__ciqiu:addEffect(fk.HpChanged, {
  can_trigger = function(self, event, target, player, data)
    return not target.dead and target.hp == 0 and (data.extra_data or {}).wd__ciqiu_check == player.id
  end,
  on_use = function(self, event, target, player, data)
    player.room:killPlayer({
      who = target.id,
      damage = data.damageEvent,
    })
    player.room:handleAddLoseSkills(player, "-" .. wd__ciqiu.name, nil, true, false)
  end,
})

wd__ciqiu:addEffect(fk.BeforeHpChanged, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(wd__ciqiu.name) and data.num < 0 and data.damageEvent and
      data.damageEvent.from == player and not target:isWounded() and
      data.damageEvent.card and data.damageEvent.card.trueName == "slash"
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.wd__ciqiu_check = player.id
  end,
})

return wd__ciqiu
