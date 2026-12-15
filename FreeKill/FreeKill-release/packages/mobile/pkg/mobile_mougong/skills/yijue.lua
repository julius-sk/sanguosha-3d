
local yijue = fk.CreateSkill({
  name = "mou__yijue",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["mou__yijue"] = "义绝",
  [":mou__yijue"] = "锁定技，当其他角色于你的回合内受到你造成的致命伤害时（每名角色限一次），防止之，" ..
  "且直到回合结束，当你使用牌指定其为目标时，取消之。",

  ["@[list]mou__yijue"] = "义绝",

  ["$mou__yijue1"] = "承君之恩，今日尽报。",
  ["$mou__yijue2"] = "下次沙场相见，关某定不留情。",
}

yijue:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return
      data.from == player and
      player:hasSkill(yijue.name) and
      player.room:getCurrent() == player and
      player ~= data.to and
      data.to:isAlive() and
      data.damage >= math.max(0, data.to.hp) + data.to.shield and
      not table.contains(player:getTableMark("@[list]mou__yijue"), data.to)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "@[list]mou__yijue", data.to)
    room:setPlayerMark(data.to, "mou__yijue-turn", player.id)
    data:preventDamage()
  end,
})

yijue:addEffect(fk.TargetSpecifying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.to:getMark("mou__yijue-turn") == player.id and not data.cancelled
  end,
  on_use = function(self, event, target, player, data)
    data:cancelCurrentTarget()
  end,
})

return yijue
