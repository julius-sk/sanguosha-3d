

local yingzi = fk.CreateSkill{
  name = "wzzz__yingzi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__yingzi"] = "英姿",
  [":wzzz__yingzi"] = "锁定技，摸牌阶段，你多摸一张牌；你的手牌上限+X（X为你的体力上限）。",

  ["$wzzz__yingzi1"] = "麒麟出世，此天将兴东吴也。",
  ["$wzzz__yingzi2"] = "麒麟子孙，终将执掌中原大地。",
}

yingzi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1
  end,
})

yingzi:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(self.name) then
      return player.maxHp
    end
  end
})

return yingzi
