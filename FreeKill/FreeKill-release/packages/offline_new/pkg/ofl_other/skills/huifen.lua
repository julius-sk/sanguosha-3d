local huifen = fk.CreateSkill{
  name = "huifen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["huifen"] = "恚怒",
  [":huifen"] = "锁定技，你必须质疑〖蛊惑〗。",
}

huifen:addEffect("targetmod", {
})

return huifen
