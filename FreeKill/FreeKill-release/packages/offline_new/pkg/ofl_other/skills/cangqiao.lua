
local cangqiao = fk.CreateSkill {
  name = "cangqiao",
}

Fk:loadTranslationTable{
  ["cangqiao"] = "藏巧",
  [":cangqiao"] = "每轮开始时，你可以获得游戏外或弃牌堆中的【折戟】、【女装】、【驽马】各至多一张；你使用上述牌时可以将手牌摸至你的体力上限。",

  ["#cangqiao-prey"] = "藏巧：你可以获得【折戟】【女装】【驽马】",
  ["#cangqiao-invoke"] = "藏巧：你可以将手牌摸至体力上限",
}

cangqiao:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(cangqiao.name) and
      table.find(player.room:getBanner(cangqiao.name) or {}, function (id)
        return player.room:getCardArea(id) == Card.Void or table.contains(player.room.discard_pile, id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(room:getBanner(cangqiao.name), function (id)
      return room:getCardArea(id) == Card.Void or table.contains(room.discard_pile, id)
    end)
    cards = room:askToCards(player, {
      min_num = 1,
      max_num = 3,
      include_equip = false,
      skill_name = cangqiao.name,
      cancelable = true,
      pattern = tostring(Exppattern{ id = cards }),
      prompt = "#cangqiao-prey",
      expand_pile = cards,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, player, fk.ReasonJustMove, cangqiao.name, nil, true, player)
  end,
})

cangqiao:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(cangqiao.name) and
      player:getHandcardNum() < player.maxHp and
      table.contains(player.room:getBanner(cangqiao.name) or {}, data.card.id)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = cangqiao.name,
      prompt = "#cangqiao-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(player.maxHp - player:getHandcardNum(), cangqiao.name)
  end,
})

cangqiao:addAcquireEffect(function (self, player, is_start, src)
  local room = player.room
  local banner = room:getBanner(cangqiao.name) or {}
  local cards = {}
  for _, info in ipairs({
    { "broken_halberd", Card.Club, 1 },
    { "women_dress", Card.Heart, 9 },
    { "inferior_horse", Card.Club, 13 },
  }) do
    local card = room:printCard(info[1], info[2], info[3])
    room:setCardMark(card, "@@present", 1)
    table.insert(cards, card.id)
  end
  table.insertTable(banner, cards)
  room:setBanner(cangqiao.name, banner)
  for _, p in ipairs(room.players) do
    room:handleAddLoseSkills(p, "present_skill&", nil, false, true)
  end
end)

return cangqiao
