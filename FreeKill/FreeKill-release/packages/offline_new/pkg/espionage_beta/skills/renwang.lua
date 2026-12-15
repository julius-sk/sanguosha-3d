local renwang = fk.CreateSkill {
  name = "es__renwang",
}

Fk:loadTranslationTable{
  ["es__renwang"] = "人望",
  [":es__renwang"] = "出牌阶段限一次，你可以选择弃牌堆中一张黑色基本牌，令一名角色获得之。",

  ["#es__renwang"] = "人望：令一名角色获得弃牌堆中一张黑色基本牌",
}

renwang:addEffect("active", {
  anim_type = "support",
  prompt = "#es__renwang",
  max_phase_use_time = 1,
  card_num = 1,
  target_num = 1,
  expand_pile = function (self)
    return table.filter(Fk:currentRoom().discard_pile, function (id)
      return Fk:getCardById(id).type == Card.TypeBasic and Fk:getCardById(id).color == Card.Black
    end)
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(renwang.name, Player.HistoryPhase) == 0 and
      table.find(Fk:currentRoom().discard_pile, function (id)
        return Fk:getCardById(id).type == Card.TypeBasic and Fk:getCardById(id).color == Card.Black
      end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(Fk:currentRoom().discard_pile, to_select)
  end,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    room:moveCardTo(effect.cards, Card.PlayerHand, effect.tos[1], fk.ReasonJustMove, renwang.name, nil, true, effect.from)
  end
})

return renwang
