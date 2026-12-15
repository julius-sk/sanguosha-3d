
local zhaofud = fk.CreateSkill {
  name = "analeptic__zhaofud",
}

Fk:loadTranslationTable{
  ["analeptic__zhaofud"] = "照抚",
  [":analeptic__zhaofud"] = "你可以弃置所有手牌，视为使用【酒】。",
}

zhaofud:addEffect("viewas", {
  pattern = "analeptic",
  prompt = "#zhaofud-viewas:::analeptic",
  filter_pattern = function (self, player, card_name, selected_cards)
    return {
      max_num = 0,
      min_num = 0,
      pattern = ".",
    }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local card = Fk:cloneCard("analeptic")
    cards = table.filter(player:getCardIds("h"), function (id)
      return not player:prohibitDiscard(id)
    end)
    card:addFakeSubcards(cards)
    card.skillName = "zhaofud"
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    room:throwCard(use.card.fake_subcards, "zhaofud", player, player)
    room:handleAddLoseSkills(player, "-"..zhaofud.name)
  end,
  enabled_at_play = function(self, player)
    return table.find(player:getCardIds("h"), function (id)
        return not player:prohibitDiscard(id)
      end)
  end,
  enabled_at_response = function (self, player, response)
    return not response and
      table.find(player:getCardIds("h"), function (id)
        return not player:prohibitDiscard(id)
      end)
  end,
})

zhaofud:addEffect(fk.TurnEnd, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhaofud.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "-"..zhaofud.name)
  end,
})

return zhaofud
