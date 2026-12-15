local juexiang = fk.CreateSkill{
  name = "ofl__juexiang",
}

Fk:loadTranslationTable{
  ["ofl__juexiang"] = "绝响",
  [":ofl__juexiang"] = "当你死亡时，你可以将牌堆中所有♣牌移出游戏，然后令一名角色摸两张牌；当前回合角色的下回合开始时，"..
  "将这些♣牌置入弃牌堆。",

  ["#ofl__juexiang-choose"] = "绝响：你可以将牌堆中所有♣牌移出游戏，令一名角色摸两张牌",
  ["@@ofl__juexiang"] = "绝响",

  ["$ofl__juexiang1"] = "今日广陵曲，千古成绝唱。",
  ["$ofl__juexiang2"] = "曲断弦绝，空留余响。",
}

juexiang:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juexiang.name, false, true) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = juexiang.name,
      prompt = "#ofl__juexiang-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = table.filter(room.draw_pile, function (id)
      return Fk:getCardById(id).suit == Card.Club
    end)
    if #cards > 0 then
      if room:getCurrent() and not room:getCurrent().dead then
        room:setPlayerMark(room:getCurrent(), "@@ofl__juexiang", table.simpleClone(cards))
      end
      room:moveCardTo(cards, Card.Void, nil, fk.ReasonJustMove, juexiang.name, nil, true, player)
    end
    if not to.dead then
      to:drawCards(2, juexiang.name)
    end
  end,
})

juexiang:addEffect(fk.TurnStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@@ofl__juexiang") ~= 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getTableMark("@@ofl__juexiang"), function (id)
      return room:getCardArea(id) == Card.Void
    end)
    if #cards > 0 then
      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonJustMove, juexiang.name, nil, true)
    end
    room:setPlayerMark(player, "@@ofl__juexiang", 0)
  end,
})

return juexiang
