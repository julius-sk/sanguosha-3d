-- General: tj146__guansuo (关索)  Skill: tj146__xiefang (撷芳)
-- adapted from mobile/pkg/mobile_sp/skills/xiefang.lua (GPL-3.0)
local xiefang = fk.CreateSkill {
  name = "tj146__xiefang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj146__xiefang"] = "撷芳",
  [":tj146__xiefang"] = "锁定技，你计算与其他角色的距离-X，你的手牌上限+X（X为全场女性角色数且至少为1）。",
}

local function getX()
  local n = #table.filter(Fk:currentRoom().alive_players, function(p)
    return p:isFemale()
  end)
  return math.max(n, 1)
end

xiefang:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(xiefang.name) then
      return -getX()
    end
  end,
})

xiefang:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(xiefang.name) then
      return getX()
    end
  end,
})

return xiefang
