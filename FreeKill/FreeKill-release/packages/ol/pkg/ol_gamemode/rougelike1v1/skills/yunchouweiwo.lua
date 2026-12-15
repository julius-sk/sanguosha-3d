
local yunchouweiwo = fk.CreateSkill{
  name = "ol_rouge__yunchouweiwo&",
}

Fk:loadTranslationTable{
  ["ol_rouge__yunchouweiwo&"] = "运筹帷幄",
  [":ol_rouge__yunchouweiwo&"] = "技能槽上限+1",
}

yunchouweiwo:addEffect("targetmod", {
})

return yunchouweiwo
