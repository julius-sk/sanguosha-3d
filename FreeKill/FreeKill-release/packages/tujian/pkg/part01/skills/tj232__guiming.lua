-- General: tj232__jiesunhao (界孙皓)  Skill: tj232__guiming (归命)
-- adapted from mobile/pkg/mobile_sp/skills/guiming.lua (GPL-3.0)
local tj232__guiming = fk.CreateSkill{
  name = "tj232__guiming",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj232__guiming"] = "归命",
  [":tj232__guiming"] = "主公技，锁定技，其他吴势力角色于你的回合内视为已受伤。",

}

tj232__guiming:addEffect("targetmod", {
})

return tj232__guiming
