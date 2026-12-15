
local xiaoxih = fk.CreateSkill {
  name = "xiaoxih",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["xiaoxih"] = "嚣袭",
  [":xiaoxih"] = "<a href='ctzy__confront'>对弈技</a>，当你造成伤害后，〖势斩〗本回合发动次数+1。",
}

xiaoxih:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiaoxih.name) and
      #player.room:getAlivePlayers(false) == 2
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "shizhan-turn", 1)
  end,
})

return xiaoxih
