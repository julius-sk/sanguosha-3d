
local shangdao = fk.CreateSkill{
  name = "ol_rouge__shangdao&",
}

Fk:loadTranslationTable{
  ["ol_rouge__shangdao&"] = "商道",
  [":ol_rouge__shangdao&"] = "商店中商品展示数量+1",
}

shangdao:addEffect("targetmod", {
})

return shangdao
