local anran = fk.CreateSkill{
  name = "sxfy__anran",
}

Fk:loadTranslationTable{
  ["sxfy__anran"] = "岸然",
  [":sxfy__anran"] = "当你受到伤害后，你可以摸一张牌，然后此技能摸牌数+1（至多四张）。",
}

anran:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1 + player:getMark(anran.name), anran.name)
    if not player.dead and player:getMark(anran.name) < 3 then
      room:addPlayerMark(player, anran.name, 1)
    end
  end,
})

return anran
