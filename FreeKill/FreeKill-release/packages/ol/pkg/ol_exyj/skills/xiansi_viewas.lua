
local xiansi_viewas = fk.CreateSkill {
  name = "ol_ex__xiansi&",
}

Fk:loadTranslationTable {
  ["ol_ex__xiansi&"] = "陷嗣",
  [":ol_ex__xiansi&"] = "你可以移去刘封的两张“逆”，视为对其使用一张【杀】。",

  ["#ol_ex__xiansi&"] = "陷嗣：你可以移去刘封的两张“逆”，视为对其使用一张【杀】",
}

xiansi_viewas:addEffect("viewas", {
  mute = true,
  pattern = "slash",
  prompt = "#ol_ex__xiansi&",
  expand_pile = function (self, player)
    local cards = {}
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p ~= player then
        table.insertTable(cards, p:getPile("ol_ex__liufeng_ni"))
      end
    end
    return cards
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = function (self, player, to_select, selected, selected_targets)
    local owner = Fk:currentRoom():getCardOwner(to_select)
    if owner and owner ~= player and table.contains(owner:getPile("ol_ex__liufeng_ni"), to_select) then
      if #selected == 0 then
        return true
      else
        return owner == Fk:currentRoom():getCardOwner(selected[1])
      end
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 2 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = "ol_ex__xiansi"
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    player.room:moveCardTo(use.card.fake_subcards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "ol_ex__xiansi", nil, true, player)
  end,
  enabled_at_play = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p ~= player and p:hasSkill("ol_ex__xiansi") and #p:getPile("ol_ex__liufeng_ni") > 1
    end)
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= player and p:hasSkill("ol_ex__xiansi") and #p:getPile("ol_ex__liufeng_ni") > 1
      end)
  end,
})

xiansi_viewas:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and table.contains(card.skillNames, "ol_ex__xiansi") and
      not (to:hasSkill("ol_ex__xiansi") and
      table.every(card.fake_subcards, function (id)
        return table.contains(to:getPile("ol_ex__liufeng_ni"), id)
      end))
  end,
})

return xiansi_viewas
