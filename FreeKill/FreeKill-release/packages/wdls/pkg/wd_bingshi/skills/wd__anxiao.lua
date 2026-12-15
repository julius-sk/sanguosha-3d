local wd__anxiao = fk.CreateSkill {
  name = "wd__anxio"
}

Fk:loadTranslationTable{
  ['wd__anxio'] = '安骁',
  [':wd__anxio'] = '锁定技，你不是至你距离为1的其他角色于其回合内使用的第一张牌的合法目标。',
}

wd__anxiao:addEffect('prohibit', {
  is_prohibited = function(self, from, to, card)
    if to:hasSkill(wd__anxiao.name) and from then
      return from.phase ~= Player.NotActive and from:getMark("wd__anxio-turn") == 0
    end
  end,
})

wd__anxiao:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase ~= Player.NotActive
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "wd__anxio-turn", 1)
  end,
})

return wd__anxiao
