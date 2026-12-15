local weitong = fk.CreateSkill {
  name = "ofl__weitong",
  tags = { Skill.Lord, Skill.Permanent },
}

Fk:loadTranslationTable{
  ["ofl__weitong"] = "卫统",
  [":ofl__weitong"] = "持恒技，主公技，游戏开始时，若场上有其他魏势力角色，则你因〖潜龙〗获得的武将牌改为八张。",

  ["$ofl__weitong"] = "遍观朝堂之上，何有忠君之臣？",
}

weitong:addEffect("targetmod", {
})

return weitong
