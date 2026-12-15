-- General: 曹髦 (tj062__caomao)
-- Skill: 卫统 (tj062__weitong)
-- adapted from mobile/pkg/mobile_lxxh/skills/weitong.lua (GPL-3.0)
local tj062__weitong = fk.CreateSkill {
  name = "tj062__weitong",
  tags = { Skill.Lord, Skill.Permanent },
}

Fk:loadTranslationTable{
  ["tj062__weitong"] = "卫统",
  [":tj062__weitong"] = "持恒技，主公技，游戏开始时，若场上有其他魏势力角色且你拥有“潜龙”，你因“潜龙”于游戏开始时获得的道心值改为60点。",
}

tj062__weitong:addEffect("targetmod", {
})

return tj062__weitong
