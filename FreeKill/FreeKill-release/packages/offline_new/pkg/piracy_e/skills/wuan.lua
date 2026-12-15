local wuan = fk.CreateSkill{
  name = "ofl__wuan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__wuan"] = "武安",
  [":ofl__wuan"] = "锁定技，你造成伤害后，你造成的伤害永久+1，且受到你伤害的角色本回合非锁定技失效，本回合你对其使用牌无次数限制。",
}

wuan:addEffect(fk.Damage, {
  anim_type = "offensive",
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, wuan.name, 1)
    if not data.to.dead then
      room:addTableMarkIfNeed(player, "ofl__wuan-turn", data.to)
      room:addPlayerMark(data.to, MarkEnum.UncompulsoryInvalidity.."-turn", 1)
    end
  end,
})

wuan:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark(wuan.name) > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark(wuan.name))
  end,
})

wuan:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("ofl__wuan-turn"), to)
  end,
})

return wuan
