
local changzui = fk.CreateSkill {
  name = "changzui",
}

Fk:loadTranslationTable{
  ["changzui"] = "长醉",
  [":changzui"] = "你的【酒】对一回合内的【杀】均生效；你可以将装备牌当【酒】使用。",

  ["#changzui"] = "长醉：将装备牌当【酒】使用",
}

changzui:addEffect("viewas", {
  anim_type = "support",
  pattern = "analeptic",
  prompt = "#changzui",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("analeptic")
    card:addSubcard(cards[1])
    card.skillName = changzui.name
    return card
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})

changzui:addEffect(fk.CardEffectFinished, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(changzui.name) and
      data.card.trueName == "analeptic" and
      player.drank > 0 and not (data.extra_data or {}).analepticRecover
  end,
  on_refresh = function (self, event, target, player, data)
    local n = 1 + ((data.extra_data or {}).additionalDrank or 0)
    player.room:addPlayerMark(player, "changzui-turn", n)
  end,
})

changzui:addEffect(fk.PreCardUse, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and
      player:getMark("changzui-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    player.drank = player.drank + player:getMark("changzui-turn")
    room:broadcastProperty(player, "drank")
  end,
})

return changzui
