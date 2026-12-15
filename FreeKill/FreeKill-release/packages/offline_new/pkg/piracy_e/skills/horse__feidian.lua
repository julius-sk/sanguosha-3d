local feidian = fk.CreateSkill{
  name = "horse__feidian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["horse__feidian"] = "妃殿",
  [":horse__feidian"] = "锁定技，你的<font color='red'>♥</font>牌无距离次数限制且点数视为K；"..
  "点数小于K的牌不能响应你使用的<font color='red'>♥</font>牌。",
}

feidian:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(feidian.name) and
      data.card.suit == Card.Heart and not data.extraUse
  end,
  on_use = function(self, event, target, player, data)
    data.extraUse = true
    player:addCardUseHistory(data.card.trueName, -1)
  end,
})

feidian:addEffect("filter", {
  mute = true,
  card_filter = function(self, to_select, player)
    return player:hasSkill(feidian.name) and to_select.suit == Card.Heart and
      table.contains(player:getCardIds("h"), to_select.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(card.name, Card.Heart, 13)
  end,
})

feidian:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:hasSkill(feidian.name) and card:matchVSPattern(".|.|heart")
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and player:hasSkill(feidian.name) and card:matchVSPattern(".|.|heart")
  end,
})

feidian:addEffect(fk.HandleAskForPlayCard, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(feidian.name) and data.eventData and data.eventData.from == player and
      data.eventData.card.suit == Card.Heart
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if not data.afterRequest then
      room:setBanner(feidian.name, 1)
    else
      room:setBanner(feidian.name, 0)
    end
  end,
})

feidian:addEffect(fk.AskForCardUse, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(feidian.name) and
      data.eventData and data.eventData.from == player and
      data.eventData.card.suit == Card.Heart
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setBanner(feidian.name, 1)
  end,
})

feidian:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card and Fk:currentRoom():getBanner(feidian.name) then
      return card.number < 13 and card.number > 0
    end
  end,
})

return feidian
