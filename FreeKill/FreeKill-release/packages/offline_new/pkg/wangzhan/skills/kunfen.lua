
local kunfen = fk.CreateSkill {
  name = "wzzz__kunfen",
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) > 0 then
      return "wzzz__kunfen_inner"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__kunfen"] = "困奋",
  [":wzzz__kunfen"] = "结束阶段，你可以失去1点体力，然后摸两张牌。",

  [":wzzz__kunfen_inner"] = "结束阶段，你可以失去1点体力，然后摸两张牌，且可以视为使用一张【火攻】。",

  ["#wzzz__kunfen-use"] = "困奋：你可以视为使用一张【火攻】",

  ["$wzzz__kunfen1"] = "纵使困顿难行，亦当砥砺奋进！",
  ["$wzzz__kunfen2"] = "兴蜀需时，众将且勿惫怠！",
}

kunfen:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kunfen.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, kunfen.name, player)
    if not player.dead then
      player:drawCards(2, kunfen.name)
    end
    if not player.dead and player:getMark(kunfen.name) > 0 then
      room:askToUseVirtualCard(player, {
        name = "fire_attack",
        skill_name = kunfen.name,
        prompt = "#wzzz__kunfen-use",
        cancelable = true,
      })
    end
  end,
})

return kunfen
