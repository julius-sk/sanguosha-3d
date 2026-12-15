
local chema = fk.CreateSkill {
  name = "ofl__weisi_chema&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_chema&"] = "车马",
  [":ofl__weisi_chema&"] = "其他角色计算与你的距离+1，你计算与其他角色的距离-1。",
}

chema:addEffect("distance", {
  correct_func = function(self, from, to)
    local n = 0
    if table.contains(from:getTableMark("@[ofl__weisi]"), chema.name) then
      n = n - 1
    end
    if table.contains(to:getTableMark("@[ofl__weisi]"), chema.name) then
      n = n + 1
    end
    return n
  end,
})

return chema
