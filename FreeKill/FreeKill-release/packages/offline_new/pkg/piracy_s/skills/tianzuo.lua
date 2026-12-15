
local tianzuo = fk.CreateSkill {
  name = "ofl__tianzuo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__tianzuo"] = "天佐",
  [":ofl__tianzuo"] = "锁定技，游戏开始时，你获得八张【奇正相生】，然后将其中六张加入游戏牌堆混洗；【奇正相生】对你无效。",

  ["#ofl__tianzuo-ask"] = "天佐：将六张【奇正相生】洗入游戏牌堆",
}

tianzuo:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tianzuo.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local name = "raid_and_frontal_attack"
    local cards = {
      { name, Card.Spade, 2 },
      { name, Card.Spade, 4 },
      { name, Card.Spade, 6 },
      { name, Card.Spade, 8 },
      { name, Card.Club, 3 },
      { name, Card.Club, 5 },
      { name, Card.Club, 7 },
      { name, Card.Club, 9 },
    }
    local ids = {}
    for _, c in ipairs(cards) do
      table.insert(ids, room:printCard(table.unpack(c)).id)
    end
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, tianzuo.name, nil, true, player)
    if player:isKongcheng() then return end
    ids = room:askToCards(player, {
      min_num = 6,
      max_num = 6,
      include_equip = false,
      skill_name = tianzuo.name,
      pattern = name,
      prompt = "#ofl__tianzuo-ask",
      cancelable = false,
    })
    if #ids == 0 then return end
  room:shuffleTable(cards)
  local positions = {}
  for _ = 1, #ids do
    table.insert(positions, room:random(1 + #room.draw_pile))
  end
  table.sort(positions, function (a, b)
    return a > b
  end)
  local moves = {}
  for i = 1, #ids do
    table.insert(moves, {
      ids = { ids[i] },
      from = player,
      fromArea = Card.PlayerHand,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonJustMove,
      skillName = tianzuo.name,
      moveVisible = true,
      drawPilePosition = positions[i],
    })
  end
  room:moveCards(table.unpack(moves))
  end,
})

tianzuo:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tianzuo.name) and data.to == player and
      data.card.name == "raid_and_frontal_attack"
  end,
  on_use = function (self, event, target, player, data)
    data:setNullified(player)
  end,
})

return tianzuo
