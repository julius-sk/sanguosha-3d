
local beiming = fk.CreateSkill {
  name = "ofl__beiming",
  attached_skill_name = "ofl__beiming_viewas&",
}

Fk:loadTranslationTable{
  ["ofl__beiming"] = "孛明",
  [":ofl__beiming"] = "出牌阶段限一次，你可以获得上一张进入弃牌堆的装备牌，然后可以将此牌置入另一名角色的装备区，若如此做，" ..
  "你再以此法获得一张装备牌。因此获得装备牌的角色可以将此牌当作【酒】或无距离限制且无视防具的【杀】使用。",

  ["#ofl__beiming"] = "孛明：获得上一张进入弃牌堆的装备，然后可以将此牌置入其他角色装备区并再获得一张",
  ["@@ofl__beiming-inhand"] = "孛明",
  ["#ofl__beiming-choose"] = "孛明：你可以将此牌置入其他角色的装备区，然后你再获得一张装备牌",
}

local function getCard(room)
  local card
  room.logic:getEventsByRule(GameEvent.MoveCards, 1, function (e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId).type == Card.TypeEquip and
            table.contains(room.discard_pile, info.cardId) then
            card = info.cardId
            return true
          end
        end
      end
    end
  end, 0, Player.HistoryGame)
  return card
end

beiming:addEffect("active", {
  anim_type = "drawcard",
  max_phase_use_time = 1,
  prompt = "#ofl__beiming",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(beiming.name, Player.HistoryPhase) == 0 and
      table.find(Fk:currentRoom().discard_pile, function (id)
        return Fk:getCardById(id).type == Card.TypeEquip
      end)
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local card = getCard(room)
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, beiming.name, nil, true, player, "@@ofl__beiming-inhand")
    if not table.contains(player:getCardIds("h"), card) then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:canMoveCardIntoEquip(card, false)
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl__beiming-choose",
      skill_name = beiming.name,
      cancelable = true,
    })
    if #to == 0 then return end
    room:moveCardIntoEquip(to[1], card, beiming.name, false, player)
    if table.contains(to[1]:getCardIds("e"), card) then
      room:setCardMark(Fk:getCardById(card), "@@ofl__beiming-inhand", 1)
    end
    if player.dead then return end
    card = getCard(room)
    if card then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, beiming.name, nil, true, player, "@@ofl__beiming-inhand")
    end
  end,
})

beiming:addAcquireEffect(function (self, player, is_start, src)
  player.room:handleAddLoseSkills(player, "ofl__beiming_viewas&", nil, false, true)
end)

return beiming
