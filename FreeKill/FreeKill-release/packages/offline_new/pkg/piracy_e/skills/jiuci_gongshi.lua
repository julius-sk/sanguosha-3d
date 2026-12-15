
local gongshi = fk.CreateSkill {
  name = "ofl__weisi_gongshi&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_gongshi&"] = "弓矢",
  [":ofl__weisi_gongshi&"] = "你的攻击范围+X（X为你获得的“九锡”牌数）。",
}

gongshi:addEffect("atkrange", {
  correct_func = function(self, from, to)
    if table.contains(from:getTableMark("@[ofl__weisi]"), gongshi.name) then
      return #from:getTableMark("@[ofl__weisi]")
    end
  end,
})

return gongshi
