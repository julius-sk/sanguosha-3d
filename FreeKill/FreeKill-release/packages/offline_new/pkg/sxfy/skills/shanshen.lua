local shanshen = fk.CreateSkill {
  name = "sxfy__shanshen",
}

Fk:loadTranslationTable {
  ["sxfy__shanshen"] = "善身",
  [":sxfy__shanshen"] = "当一名角色死亡时，若伤害来源不是你，你可以回复1点体力。",
}

shanshen:addEffect(fk.Death, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shanshen.name) and player:isWounded() and
      not(data.damage and data.damage.from == player)
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover {
      who = player,
      num = 1,
      recoverBy = player,
      skillName = shanshen.name,
    }
  end,
})

return shanshen
