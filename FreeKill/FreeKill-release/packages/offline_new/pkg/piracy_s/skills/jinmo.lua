local jinmo = fk.CreateSkill {
  name = "ofl__jinmo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__jinmo"] = "浸魔",
  [":ofl__jinmo"] = "锁定技，当你受到伤害时，你摸X张牌，令此伤害-1。回合结束时，你失去X点体力（X为此技能本回合发动次数）。",
}

jinmo:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  on_use = function (self, event, target, player, data)
    player:drawCards(player:usedSkillTimes(jinmo.name, Player.HistoryTurn), jinmo.name)
    data:changeDamage(-1)
  end,
})

jinmo:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(jinmo.name) and
      player:usedSkillTimes(jinmo.name, Player.HistoryTurn) > 0
  end,
  on_use = function (self, event, target, player, data)
    player.room:loseHp(player, player:usedSkillTimes(jinmo.name, Player.HistoryTurn) - 1, jinmo.name)
  end,
})

return jinmo
