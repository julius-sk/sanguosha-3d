local skill = fk.CreateSkill {
  name = "#wd_baihu_skill",
  tags = { Skill.Compulsory },
  attached_equip = "wd_baihu",
}

skill:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(skill.name) then
      return 1
    end
  end,
})

return skill
