local wd__suqi_active = fk.CreateSkill {
  name = "wd__suqi_active"
}

Fk:loadTranslationTable {
  ['wd__suqi_active'] = '肃齐',
  ['wd__suqi'] = '肃齐',
}

wd__suqi_active:addEffect('active', {
  mute = true,
  min_card_num = 1,
  max_card_num = 2,
  target_num = 1,
  card_filter = function(self, player, to_select, selected)
    return Fk:getCardById(to_select):getMark("wd__suqi") > 0 and #selected < 2
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    local target = Fk:currentRoom():getPlayerById(to_select)
    return #selected == 0 and target:getMark("wd__suqi_target-phase") > 0 and target:getMark("wd__suqi_num-phase") <= 2 - #selected_cards
  end,
  on_use = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    local target = room:getPlayerById(effect.tos[1])
    room:doIndicate(player.id, {target.id})
    for _, id in ipairs(effect.cards) do
      room:setCardMark(Fk:getCardById(id), "wd__suqi", 0)
    end
    room:addPlayerMark(target, "wd__suqi_num-phase", #effect.cards)
    local fakemove = {
      from = player.id,
      toArea = Card.Void,
      moveInfo = table.map(effect.cards, function(id) return {cardId = id, fromArea = Card.PlayerHand} end),
      moveReason = fk.ReasonGive,
    }
    room:notifyMoveCards({player}, {fakemove})
    room:moveCards({
      fromArea = Card.Void,
      ids = effect.cards,
      to = target.id,
      toArea = Card.PlayerHand,
      moveReason = fk.ReasonGive,
      skillName = wd__suqi_active.name,
    })
  end,
})

return wd__suqi_active
