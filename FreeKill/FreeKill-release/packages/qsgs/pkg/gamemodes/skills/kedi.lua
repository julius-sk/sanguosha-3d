local kedi = fk.CreateSkill {
  name = "impasse_kedi",
}

Fk:loadTranslationTable {
  ["impasse_kedi"] = "克敌",
  [":impasse_kedi"] = "你受到伤害后，可摸X张牌（X为你的体力值）。暴走：X为存活角色数。",
}

kedi:addEffect(fk.Damaged, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("impasse_frantic") > 0 then
      player:drawCards(#room.alive_players, kedi.name)
    else
      player:drawCards(player.hp, kedi.name)
    end
  end,
})

return kedi
