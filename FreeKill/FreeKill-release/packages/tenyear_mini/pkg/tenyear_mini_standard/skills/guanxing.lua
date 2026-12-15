
local guanxing = fk.CreateSkill{
  name = "ty_m__guanxing",
}

Fk:loadTranslationTable{
  ["ty_m__guanxing"] = "观星",
  [":ty_m__guanxing"] = "准备阶段或结束阶段，你可以观看牌堆顶五张牌，然后以任意顺序置于牌堆顶或牌堆顶。",

  ["$ty_m__guanxing1"] = "",
  ["$ty_m__guanxing2"] = "",
}

guanxing:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guanxing.name) and
    (player.phase == Player.Start or player.phase == Player.Finish)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:askToGuanxing(player, { cards = room:getNCards(5) })
  end,
})

return guanxing
