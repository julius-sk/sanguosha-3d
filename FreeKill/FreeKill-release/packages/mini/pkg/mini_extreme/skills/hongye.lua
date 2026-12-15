local hongye = fk.CreateSkill{
  name = "mini__hongye",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__hongye"] = "洪业",
  [":mini__hongye"] = "锁定技，你失去过牌的回合结束时，若有角色本回合使用了你未使用过的类别的牌，你从牌堆获得这些类别的牌各一张，"..
  "否则你回复1点体力。",

  ["$mini__hongye1"] = "",
  ["$mini__hongye2"] = "",
}

hongye:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(hongye.name) and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local types, types2 = {}, {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.from == player then
        table.insert(types, use.card.type)
      else
        table.insert(types2, use.card.type)
      end
    end, Player.HistoryTurn)
    types = table.filter(types2, function (t)
      return not table.contains(types, t)
    end)
    if #types > 0 then
      local cards = { {}, {}, {} }
      for _, id in ipairs(room.draw_pile) do
        local t = Fk:getCardById(id).type
        if table.contains(types, t) then
          cards[t] = cards[t] or {}
          table.insert(cards[t], id)
        end
      end
      if next(cards) then
        local ids = {}
        for _, id in pairs(cards) do
          table.insert(ids, room:tableRandomPick(id))
        end
        room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, hongye.name, nil, false, player)
      end
    else
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = hongye.name,
      }
    end
  end,
})

return hongye
