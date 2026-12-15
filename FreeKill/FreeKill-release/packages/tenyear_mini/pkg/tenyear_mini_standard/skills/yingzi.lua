
local yingzi = fk.CreateSkill{
  name = "ty_m__yingzi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__yingzi"] = "英姿",
  [":ty_m__yingzi"] = "锁定技，摸牌阶段，你多摸X张牌（X为你已损失体力值+1）；你的手牌上限等于体力上限。",

  ["$ty_m__yingzi1"] = "",
  ["$ty_m__yingzi2"] = "",
}

yingzi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1 + player:getLostHp()
  end,
})

yingzi:addEffect("maxcards", {
  fixed_func = function(self, player)
    if player:hasSkill(yingzi.name) then
      return player.maxHp
    end
  end
})

return yingzi
