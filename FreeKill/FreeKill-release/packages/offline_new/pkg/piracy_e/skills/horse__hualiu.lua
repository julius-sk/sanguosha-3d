
local hualiu = fk.CreateSkill{
  name = "horse__hualiu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["horse__hualiu"] = "华琉",
  [":horse__hualiu"] = "锁定技，其他角色计算与你距离+X，你摸牌阶段额外摸X张牌，手牌上限+X（X为你的速度值，至少为1）。",
}

hualiu:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + math.max(player:getMark("@ofl_speed"), 1)
  end,
})

hualiu:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(hualiu.name) then
      return math.max(player:getMark("@ofl_speed"), 1)
    end
  end,
})

hualiu:addEffect("distance", {
  correct_func = function (self, from, to, card)
    if to:hasSkill(hualiu.name) then
      return math.max(to:getMark("@ofl_speed"), 1)
    end
  end,
})

return hualiu
