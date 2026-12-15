
local guansha = fk.CreateSkill {
  name = "ofl_shi__guansha",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl_shi__guansha"] = "灌沙",
  [":ofl_shi__guansha"] = "限定技，结束阶段，你可以将你所有的牌随机置入牌堆，然后从弃牌堆中获得等量的基本牌和非基本牌。",

  ["#ofl_shi__guansha-prey"] = "灌沙：获得%arg张基本牌和非基本牌",

  ["$ofl_shi__guansha1"] = "今趁天寒，可灌沙为城，不过达晓之功。",
  ["$ofl_shi__guansha2"] = "如此坚壁可成，虽金汤之固，未能过也。",
}

Fk:addPoxiMethod{
  name = guansha.name,
  prompt = function (data, extra_data, selected)
    return "#ofl_shi__guansha-prey:::"..math.floor(extra_data.num)
  end,
  card_filter = function(to_select, selected, data, extra_data)
    local n1, n2 = 0, 0
    for _, id in ipairs(selected) do
      if Fk:getCardById(id).type == Card.TypeBasic then
        n1 = n1 + 1
      else
        n2 = n2 + 1
      end
    end
    if Fk:getCardById(to_select).type == Card.TypeBasic then
      return n1 + 1 <= extra_data.num
    else
      return n2 + 1 <= extra_data.num
    end
  end,
  feasible = function (selected, data, extra_data)
    return #selected > 0
  end,
}

guansha:addEffect(fk.EventPhaseEnd, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guansha.name) and player.phase == Player.Finish and
      player:usedSkillTimes(guansha.name, Player.HistoryGame) == 0 and
      not player:isNude()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:getCardIds("he")
    local x = #cards
    room:shuffleTable(cards)
    local positions = {}
    local y = #room.draw_pile
    for _ = 1, x, 1 do
      table.insert(positions, math.random(y + 1))
    end
    table.sort(positions, function (a, b)
      return a > b
    end)
    local moveInfos = {}
    for i = 1, x, 1 do
      table.insert(moveInfos, {
        ids = { cards[i] },
        from = player.id,
        toArea = Card.DrawPile,
        moveReason = fk.ReasonJustMove,
        skillName = guansha.name,
        drawPilePosition = positions[i],
        proposer = player,
      })
    end
    room:moveCards(table.unpack(moveInfos))
    if player.dead or #room.discard_pile == 0 then return end
    cards = room:askToPoxi(player, {
      poxi_type = guansha.name,
      data = { { "pile_discard", room.discard_pile } },
      cancelable = false,
      extra_data = {
        num = x,
      }
    })
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, guansha.name, nil, true, player)
  end,
})

return guansha
