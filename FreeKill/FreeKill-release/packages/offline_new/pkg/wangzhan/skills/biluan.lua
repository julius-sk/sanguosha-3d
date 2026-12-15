local biluan = fk.CreateSkill {
  name = "wzzz__biluan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["wzzz__biluan"] = "避乱",
  [":wzzz__biluan"] = "锁定技，其他角色计算与你的距离+X（X为你装备区内的牌数）。",
}

biluan:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(biluan.name) then
      return #to:getCardIds("e")
    end
  end,
})

return biluan
