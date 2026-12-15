
local biyue = fk.CreateSkill{
  name = "ty_m__biyue",
}

Fk:loadTranslationTable{
  ["ty_m__biyue"] = "闭月",
  [":ty_m__biyue"] = "结束阶段，你可以摸一张牌。若你的手牌数小于体力值，则改为摸两张牌。",

  ["$ty_m__biyue1"] = "",
  ["$ty_m__biyue2"] = "",
}

biyue:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(biyue.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(player:getHandcardNum() < player.hp and 2 or 1, biyue.name)
  end,
})

return biyue
