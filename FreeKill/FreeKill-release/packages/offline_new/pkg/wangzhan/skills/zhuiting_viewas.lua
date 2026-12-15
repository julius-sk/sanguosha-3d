local zhuiting_viewas = fk.CreateSkill {
  name = "wzzz__zhuiting_viewas&"
}

Fk:loadTranslationTable{
  ["wzzz__zhuiting_viewas&"] = "坠廷",
  [":wzzz__zhuiting_viewas&"] = "当一张锦囊牌对刘协生效前，你可以将一张与之颜色相同的手牌当【无懈可击】使用。",

  ["#wzzz__zhuiting_viewas"] = "坠廷：你可以将一张与之颜色相同的手牌当【无懈可击】使用。",
}

zhuiting_viewas:addEffect("viewas", {
  anim_type = "control",
  pattern = "nullification",
  prompt = "#wzzz__zhuiting_viewas",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return
      #selected == 0 and
      table.contains(player:getHandlyIds(), to_select) and
      Fk:getCardById(to_select).color == player:getMark("wzzz__zhuiting_activated") and
      player:getMark("wzzz__zhuiting_activated") ~= Card.NoColor
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("nullification")
    card.skillName = "wzzz__zhuiting"
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_response = function(self, player, response)
    return
      not response and
      (response == nil or player:getMark("wzzz__zhuiting_activated") ~= 0) and
      #player:getHandlyIds() > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 and data.to and data.to:hasSkill("wzzz__zhuiting") and
      data.card.color ~= Card.NoColor
  end,
})

zhuiting_viewas:addEffect(fk.HandleAskForPlayCard, {
  can_refresh = function(self, event, target, player, data)
    if data.afterRequest and (data.extra_data or {}).wzzz__zhuiting_effected then
      return player:getMark("wzzz__zhuiting_activated") ~= 0
    end

    return
      player:hasSkill(zhuiting_viewas.name) and
      data.eventData and
      data.eventData.to and
      data.eventData.to:hasSkill("wzzz__zhuiting") and
      Exppattern:Parse(data.pattern):match(Fk:cloneCard("nullification"))
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if data.afterRequest then
      room:setPlayerMark(player, "wzzz__zhuiting_activated", 0)
    else
      room:setPlayerMark(player, "wzzz__zhuiting_activated", data.eventData.card.color)
      data.extra_data = data.extra_data or {}
      data.extra_data.wzzz__zhuiting_effected = true
    end
  end,
})

return zhuiting_viewas
