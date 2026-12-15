
local hanshu = fk.CreateSkill {
  name = "mini__hanshu",
}

Fk:loadTranslationTable{
  ["mini__hanshu"] = "函数",
  [":mini__hanshu"] = "其他角色每回合使用第一张牌时，你记录其点数为X；其本回合使用点数为X的牌后，你摸两张牌。",

  ["@hanshu-turn"] = "函数",
}

hanshu:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(hanshu.name) and target == player.room:getCurrent() and
      player:getMark("@hanshu-turn") == tostring(data.card.number)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, hanshu.name)
  end,
})

hanshu:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(hanshu.name) and target ~= player and target == player.room:getCurrent() and
      player:getMark("@hanshu-turn") == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@hanshu-turn", tostring(data.card.number))
    room:addTableMarkIfNeed(player, hanshu.name, data.card.number)
  end,
})

return hanshu
