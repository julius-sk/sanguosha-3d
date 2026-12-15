
local feiying = fk.CreateSkill {
  name = "ofl__feiying",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__feiying"] = "飞影",
  [":ofl__feiying"] = "锁定技，你使用牌无距离限制。",
}

feiying:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return player:hasSkill(feiying.name) and card
  end,
})

return feiying
