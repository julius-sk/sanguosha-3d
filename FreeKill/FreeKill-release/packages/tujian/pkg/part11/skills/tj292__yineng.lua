-- Unit: 飞熊军 (tj292__feixiongjun) / Skill: 异能 (tj292__yineng)  -- original
-- 效果写在李傕郭汜的「狼袭」「贪狈」里（调用 summon_util 的 S.yineng）。
local yineng = fk.CreateSkill {
  name = "tj292__yineng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj292__yineng"] = "异能",
  [":tj292__yineng"] = "锁定技，当李傕郭汜发动技能时，你解除“游击”状态，若你与技能目标距离为1，则此次发动去掉技能中的“随机”描述。",
}

return yineng
