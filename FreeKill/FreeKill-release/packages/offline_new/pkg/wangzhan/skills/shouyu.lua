
local shouyu = fk.CreateSkill {
  name = "wzzz__shouyu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__shouyu"] = "守御",
  [":wzzz__shouyu"] = "锁定技，敌方角色计算与其他己方角色的距离+1。",
}

shouyu:addEffect("distance", {
  correct_func = function(self, from, to)
    if table.contains(from:getEnemies(), to) then
      return #table.filter(from:getEnemies(), function (p)
        return p:hasSkill(shouyu.name) and p ~= to
      end)
    end
  end,
})

return shouyu
