local wd__siji = fk.CreateSkill {
  name = "wd__siji"
}

Fk:loadTranslationTable{
  ['wd__siji'] = '伺机',
  [':wd__siji'] = '弃牌阶段结束时，你可以摸2X张牌（X为你于此阶段内弃置的【杀】的数量）。',
}

wd__siji:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player)
    return target == player and player:hasSkill(wd__siji.name) and player.phase == Player.Discard and player:getMark("siji-phase") > 0
  end,
  on_use = function(self, event, target, player)
    player:drawCards(2*player:getMark("siji-phase"), wd__siji.name)
  end,

  can_refresh = function(self, event, target, player)
    return player:hasSkill(wd__siji.name) and player.phase == Player.Discard
  end,
  on_refresh = function(self, event, target, player)
    for _, move in ipairs(target.data) do
      if move.from == player.id and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and Fk:getCardById(info.cardId).trueName == "slash" then
            player.room:addPlayerMark(player, "siji-phase", 1)
          end
        end
      end
    end
  end,
})

return wd__siji
