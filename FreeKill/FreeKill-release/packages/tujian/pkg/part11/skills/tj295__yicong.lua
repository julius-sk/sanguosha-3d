-- Unit: 白马义从 / Skill: 义从 (tj295__yicong)  -- original (same rule text as the classic 义从)
local yicong = fk.CreateSkill {
  name = "tj295__yicong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj295__yicong"] = "义从",
  [":tj295__yicong"] = "锁定技，你与其他角色的距离-1；若你已损失的体力值不小于2，其他角色与你的距离+1。",
}

yicong:addEffect("distance", {
  correct_func = function(self, from, to)
    local n = 0
    if from:hasSkill(yicong.name) then n = n - 1 end
    if to:hasSkill(yicong.name) and to:getLostHp() >= 2 then n = n + 1 end
    return n
  end,
})

return yicong
