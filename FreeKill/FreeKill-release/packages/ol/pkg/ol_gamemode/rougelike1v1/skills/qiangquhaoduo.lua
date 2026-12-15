
local qiangquhaoduo = fk.CreateSkill{
  name = "ol_rouge__qiangquhaoduo&",
}

Fk:loadTranslationTable{
  ["ol_rouge__qiangquhaoduo&"] = "强取豪夺",
  [":ol_rouge__qiangquhaoduo&"] = "【顺手牵羊】时目标手牌可见",
}

qiangquhaoduo:addEffect("targetmod", {
})

return qiangquhaoduo
