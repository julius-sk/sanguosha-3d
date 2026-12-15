
local yinghao = fk.CreateSkill {
  name = "yinghao",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["yinghao"] = "英豪",
  [":yinghao"] = "主公技，场上每有一名与你势力相同的角色，你的攻击范围便+1。",
}

yinghao:addEffect("atkrange", {
  correct_func = function(self, from, to)
    if from:hasSkill(yinghao.name) then
      local n = 0
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        if p.kingdom == from.kingdom then
          n = n + 1
        end
      end
      return n
    end
  end,
})

return yinghao
