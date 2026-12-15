
local shangwu = fk.CreateSkill {
  name = "shangwu",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["shangwu"] = "尚武",
  [":shangwu"] = "<a href='ctzy__confront'>对弈技</a>，你可以将装备牌当不计次数的【杀】使用。",

  ["#shangwu"] = "尚武：将一张装备牌当不计次数的【杀】使用",
}

shangwu:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#shangwu",
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    return {
      max_num = 1,
      min_num = 1,
      pattern = ".|.|.|.|.|equip",
    }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = shangwu.name
    card:addSubcard(cards[1])
    return card
  end,
  before_use = function (self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return #Fk:currentRoom().alive_players == 2
  end,
  enabled_at_response = function(self, player, response)
    return not response and #Fk:currentRoom().alive_players == 2
  end,
})

shangwu:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, shangwu.name)
  end,
})

return shangwu
