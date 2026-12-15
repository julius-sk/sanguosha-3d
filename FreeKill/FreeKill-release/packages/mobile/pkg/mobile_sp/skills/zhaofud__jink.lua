
local zhaofud = fk.CreateSkill {
  name = "jink__zhaofud",
}

Fk:loadTranslationTable{
  ["jink__zhaofud"] = "照抚",
  [":jink__zhaofud"] = "你可以弃置所有手牌，视为使用【闪】。",
}

zhaofud:addEffect("viewas", {
  pattern = "jink",
  prompt = "#zhaofud-viewas:::jink",
  filter_pattern = function (self, player, card_name, selected_cards)
    return {
      max_num = 0,
      min_num = 0,
      pattern = ".",
    }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local card = Fk:cloneCard("jink")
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
  enabled_at_play = Util.FalseFunc,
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
