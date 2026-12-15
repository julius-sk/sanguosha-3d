local weimu = fk.CreateSkill {
  name = "ofl_ex__weimu",
}

Fk:loadTranslationTable {
  ["ofl_ex__weimu"] = "帷幕",
  [":ofl_ex__weimu"] = "黑色锦囊牌对你无效；你可以将黑色非锦囊牌当【借刀杀人】使用。",

  ["#ofl_ex__weimu"] = "帷幕：你可以将一张黑色非锦囊牌当【借刀杀人】使用",
}

weimu:addEffect("viewas", {
  anim_type = "control",
  pattern = "collateral",
  prompt = "#ofl_ex__weimu",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|black|.|.|basic,equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("collateral")
    card.skillName = weimu.name
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})

weimu:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return
        data.to == player and
        player:hasSkill(weimu.name) and
        data.card.type == Card.TypeTrick and
        data.card.color == Card.Black
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:setNullified(player)
  end,
})

weimu:addEffect(fk.CardUsing, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weimu.name) and
      table.contains(data.tos, player) and
      data.card.sub_type == Card.SubtypeDelayedTrick and
      data.card.color == Card.Black
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:setNullified()
  end,
})

return weimu
