local shibei = fk.CreateSkill {
  name = "sxfy__shibei",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["sxfy__shibei"] = "矢北",
  [":sxfy__shibei"] = "限定技，当你受到伤害后，你可以回复1点体力。",
}

shibei:addEffect(fk.Damaged, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:isWounded() and
      player:hasSkill(shibei.name) and
      player:usedSkillTimes(shibei.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = shibei.name,
    }
  end,
})

return shibei
