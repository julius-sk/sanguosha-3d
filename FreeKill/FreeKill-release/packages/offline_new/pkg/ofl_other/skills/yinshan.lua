
local yinshan = fk.CreateSkill {
  name = "yinshan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["yinshan"] = "隐山",
  [":yinshan"] = "锁定技，其他角色计算与你的距离+X（X为本轮〖解卦〗的发动次数且至多为5）。",
}

yinshan:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(yinshan.name) then
      return math.min(to:usedSkillTimes("jiegua", Player.HistoryRound), 5)
    end
  end,
})

return yinshan
