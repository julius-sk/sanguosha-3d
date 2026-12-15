
local juejing = fk.CreateSkill {
  name = "ofl__juejing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__juejing"] = "绝境",
  [":ofl__juejing"] = "锁定技，你的手牌上限为4；当你进入或脱离濒死状态时，你摸一张牌。",
}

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
  fixed_func = function (self, player)
    if player:hasSkill(juejing.name) then
      return 4
    end
  end,
})

return juejing
