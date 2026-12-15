local chaoxuan = fk.CreateSkill{
  name = "chaoxuan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["chaoxuan"] = "潮炫",
  [":chaoxuan"] = "锁定技，执行“赛马”奖励时，无论有角色执行与否，你先执行一次。",
}

chaoxuan:addEffect("targetmod", {
})

return chaoxuan
