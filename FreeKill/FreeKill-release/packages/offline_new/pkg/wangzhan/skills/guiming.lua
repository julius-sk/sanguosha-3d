
local guiming = fk.CreateSkill{
  name = "wzzz__guiming",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__guiming"] = "归命",
  [":wzzz__guiming"] = "主公技，锁定技，吴势力角色于你的摸牌阶段视为已受伤的角色。",

  ["$wzzz__guiming1"] = "这是要我命归黄泉吗？",
  ["$wzzz__guiming2"] = "这就是末世皇帝的不归路！",
}

guiming:addEffect("targetmod", {
})

return guiming
