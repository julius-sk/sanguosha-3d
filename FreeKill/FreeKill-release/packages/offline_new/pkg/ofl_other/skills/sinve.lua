local sinve = fk.CreateSkill {
  name = "sinve",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["sinve"] = "肆虐",
  [":sinve"] = "暴君技，锁定技，每轮开始时，你回复所有体力。每回合限一次，当你对一名角色造成伤害时，你减1点体力上限并摸等同于" ..
      "此伤害值的牌，然后若其死亡，重置〖肆虐〗。",

  ["$sinve1"] = "",
  ["$sinve2"] = "",
}

sinve:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(sinve.name) and player:isWounded()
        and player.room:getSettings("gameMode") == "tyrannical_mode"
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:recover {
      who = player,
      num = player.maxHp - player.hp,
      recoverBy = player,
      skillName = sinve.name,
    }
  end,
})

sinve:addEffect(fk.DamageCaused, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sinve.name) and
        player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
        and player.room:getSettings("gameMode") == "tyrannical_mode"
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.sinve = player
    room:changeMaxHp(player, -1)
    if not player.dead then
      player:drawCards(data.damage, sinve.name)
    end
  end,
})

sinve:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return data.damage and data.damage.extra_data and data.damage.extra_data.sinve == player
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory("#sinve_2_trig", 0, Player.HistoryTurn)
  end,
})

return sinve
