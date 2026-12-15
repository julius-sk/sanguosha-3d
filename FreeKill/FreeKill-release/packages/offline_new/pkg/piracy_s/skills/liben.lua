
local liben = fk.CreateSkill {
  name = "ofl_evil__liben",
}

Fk:loadTranslationTable{
  ["ofl_evil__liben"] = "戾奔",
  [":ofl_evil__liben"] = "摸牌阶段，你可以多摸一张牌，本回合你使用【杀】的次数+1，且无距离限制。",
}

liben:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.n = data.n + 1
    room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", 1)
    room:addPlayerMark(player, MarkEnum.SlashBypassDistances.."-turn", 1)
  end,
})

return liben
