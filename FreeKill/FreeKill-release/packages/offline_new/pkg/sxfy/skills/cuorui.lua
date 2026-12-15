local cuorui = fk.CreateSkill{
  name = "sxfy__cuorui",
}

Fk:loadTranslationTable{
  ["sxfy__cuorui"] = "挫锐",
  [":sxfy__cuorui"] = "游戏开始时和当你杀死其他角色时，你可以将手牌数摸至X张（X为场上角色数且至多为7）。",
}

cuorui:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(cuorui.name) and
      player:getHandcardNum() < math.min(#player.room.alive_players, 7)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(math.min(#player.room.alive_players, 7) - player:getHandcardNum(), cuorui.name)
  end,
})

cuorui:addEffect(fk.Death, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(cuorui.name) and data.killer == player and
      player:getHandcardNum() < math.min(#player.room.alive_players, 7)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(math.min(#player.room.alive_players, 7) - player:getHandcardNum(), cuorui.name)
  end,
})

return cuorui
