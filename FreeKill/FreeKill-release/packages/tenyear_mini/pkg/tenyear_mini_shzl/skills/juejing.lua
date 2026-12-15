
local juejing = fk.CreateSkill {
  name = "ty_m__juejing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__juejing"] = "绝境",
  [":ty_m__juejing"] = "锁定技，你的摸牌阶段摸牌数+2，手牌上限+3；当你进入或脱离濒死状态时，你摸一张牌。",

  ["$ty_m__juejing1"] = "",
  ["$ty_m__juejing2"] = "",
}

juejing:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2
  end,
})

juejing:addEffect(fk.EnterDying, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    player:drawCards(1, juejing.name)
  end,
})

juejing:addEffect(fk.AfterDying, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    player:drawCards(1, juejing.name)
  end,
})

juejing:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(juejing.name) then
      return 3
    end
  end,
})

return juejing
