local xiaoxi = fk.CreateSkill {
  name = "ofl__xiaoxi",
}

Fk:loadTranslationTable{
  ["ofl__xiaoxi"] = "虓袭",
  [":ofl__xiaoxi"] = "游戏开始时，你获得7个标记。摸牌阶段，你改为摸标记数的牌，然后移去一个标记。",

  ["@ofl__xiaoxi"] = "虓袭",
}

xiaoxi:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiaoxi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@ofl__xiaoxi", 7)
  end,
})

xiaoxi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiaoxi.name) and
      player:getMark("@ofl__xiaoxi") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.n = player:getMark("@ofl__xiaoxi")
    player.room:removePlayerMark(player, "@ofl__xiaoxi", 1)
  end,
})

return xiaoxi
