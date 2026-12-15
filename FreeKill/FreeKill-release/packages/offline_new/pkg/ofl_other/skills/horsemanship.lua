local horsemanship = fk.CreateSkill {
  name = "horsemanship",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["horsemanship"] = "Horsemanship",
  [":horsemanship"] = "<em><b>Passive</b></em>: You abstract 1 from the distance between you and the other characters.",
}

horsemanship:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(horsemanship.name) then
      return -1
    end
  end,
})

return horsemanship
