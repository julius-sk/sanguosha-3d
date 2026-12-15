local skill = fk.CreateSkill {
  name = "#wd_crossbow_tank_skill",
  tags = { Skill.Compulsory },
  attached_equip = "wd_crossbow_tank",
}

skill:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(skill.name) then
      return -1
    end
  end,
})

skill:addEffect("targetmod", {
  residue_func = function (self, player, sk, scope, card, to)
    if player:hasSkill(skill.name) and sk.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return 1
    end
  end,
})

return skill
