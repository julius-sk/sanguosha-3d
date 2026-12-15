local daji = fk.CreateSkill {
  name = "impasse_daji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["impasse_daji"] = "大吉",
  [":impasse_daji"] = "锁定技，结束阶段，你摸X张牌（X为你的体力值）；当你受到大于1点的伤害时，令此伤害-1。暴走：X为存活角色数，且当你成为普通锦囊牌的唯一目标时，若你已受伤，此牌无效。",
}

daji:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(daji.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local frantic = player:getMark("impasse_frantic") > 0
    player:drawCards(frantic and #player.room.alive_players or player.hp)
  end,
})

daji:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(daji.name) and data.damage > 1
  end,
  on_use = function(self, event, target, player, data)
    data.damage = data.damage - 1
  end,
})

-- 暴走下专属效果
daji:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(daji.name) and
      player:isWounded() and data:isOnlyTarget(player) and player:getMark("impasse_frantic") > 0 and
      not data.cancelled and data.card:isCommonTrick()
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(player)
  end,
})

return daji
