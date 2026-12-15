
local yanxian = fk.CreateSkill{
  name = "ol_rouge__yanxian&",
}

Fk:loadTranslationTable{
  ["ol_rouge__yanxian&"] = "眼线",
  [":ol_rouge__yanxian&"] = "【过河拆桥】时目标手牌可见",
}

yanxian:addEffect("targetmod", {
})

return yanxian
