
local biyue = fk.CreateSkill({
  name = "ofl2__biyue",
})

Fk:loadTranslationTable{
  ["ofl2__biyue"] = "闭月",
  [":ofl2__biyue"] = "自己回合结束后摸一张牌。",
}

biyue:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, biyue.name)
  end,
})

return biyue
