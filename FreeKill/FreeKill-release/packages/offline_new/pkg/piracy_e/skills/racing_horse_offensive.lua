local skill = fk.CreateSkill {
  name = "#offensive__racing_horse_skill",
  tags = { Skill.Compulsory },
  attached_equip = "offensive__racing_horse",
}

skill:addEffect("distance", {
  correct_func = function(self, from, to)
    local n = 0
    if to:hasSkill(skill.name) then
      n = n + 1
    end
    if from:hasSkill(skill.name) then
      n = n - 1
    end
    return n
  end,
})

return skill
