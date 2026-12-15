
local shinie = fk.CreateSkill{
  name = "shinie",
}

Fk:loadTranslationTable{
  ["shinie"] = "噬啮",
  [":shinie"] = "每回合限一次，当你需要移除“暴怒”标记时，你可以将一名其他角色的等量体力上限当“暴怒”来移除。",

  ["#shinie-choose"] = "噬啮：令一名角色减%arg点体力上限，代替移除“暴怒”标记！",
}

shinie:addEffect("targetmod", {
})

return shinie
