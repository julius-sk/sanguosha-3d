-- General: 军兀突骨 (tj310__junwutugu) / Skill: 燃殇 (tj310__ranshang)  -- original
local ranshang = fk.CreateSkill {
  name = "tj310__ranshang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj310__ranshang"] = "燃殇",
  [":tj310__ranshang"] = "锁定技，当你受到1点火焰伤害后，你获得1枚“燃”标记；结束阶段，你失去X点体力（X为你的“燃”标记数）。你失去体力时摸一张牌。",
  ["@tj310__ran"] = "燃",
}

ranshang:addEffect(fk.Damaged, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ranshang.name) and data.damageType == fk.FireDamage
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj310__ran", data.damage)
  end,
})

ranshang:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ranshang.name) and player.phase == Player.Finish and
      player:getMark("@tj310__ran") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, player:getMark("@tj310__ran"), ranshang.name)
  end,
})

ranshang:addEffect(fk.HpLost, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ranshang.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, ranshang.name)
  end,
})

return ranshang
