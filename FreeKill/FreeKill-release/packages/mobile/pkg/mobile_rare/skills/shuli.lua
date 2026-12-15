
local shuli = fk.CreateSkill{
  name = "shuli",
}

Fk:loadTranslationTable{
  ["shuli"] = "黍离",
  [":shuli"] = "出牌阶段限一次，你可以弃置一张牌，选择一项执行：1.获得两张花色相同的牌；"..
  "2.获得一张花色相同的<a href=':chouli__analeptic'>【愁醴】</a>。",

  ["#shuli"] = "黍离：弃一张牌，获得两张花色相同的牌或获得一张花色相同的【愁醴】",
  ["shuli_suit"] = "获得两张牌",
  ["shuli_chouli"] = "获得【愁醴】",

  ["$shuli1"] = "此醴酌罢，更无所求。",
  ["$shuli2"] = "以酒伴愁有涯，而吾文思无涯。",
  ["$shuli3"] = "知我者虽少，容我者更无。",
  ["$shuli4"] = "且远人间烟火，以飨谪仙之忧。",
  ["$shuli5"] = "泉下故骨，各尽杯觞。",
  ["$shuli6"] = "前梦萦回，且饮流光。",
  ["$shuli7"] = "圣人愚怯，奚恕余彰？",
  ["$shuli8"] = "孰定清浊？思致力强。",
}

shuli:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#shuli",
  card_num = 1,
  target_num = 0,
  interaction = function(self, player)
    local choices = { "shuli_suit", "shuli_chouli" }
    return UI.OptionBox { options = choices, direct_send = true }
  end,
  can_use = function (self, player)
    return player:usedSkillTimes(shuli.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local card = Fk:getCardById(effect.cards[1])
    room:throwCard(effect.cards, shuli.name, player, player)
    if not player:isAlive() or card.suit == Card.NoSuit then
      return
    end

    local cards = {}
    if self.interaction.data == "shuli_suit" then
      local pattern = ".|.|" .. card:getSuitString()
      cards = room:getCardsFromPileByRule(pattern, 2)
      if #cards < 2 then
        local discardCards = room:getCardsFromPileByRule(pattern, 2 - #cards, "discardPile")
        table.insertTable(cards, discardCards)
      end
    else
      local name = "chouli__analeptic"
      local chouliData = {
        { name, Card.Spade, 7 },
        { name, Card.Heart, 7 },
        { name, Card.Club, 7 },
        { name, Card.Diamond, 7 },
      }
      local chouli = room:prepareDeriveCards(chouliData, shuli.name)
      local chouliInVoid = table.find(chouli, function (id)
        return room:getCardArea(id) == Card.Void and Fk:getCardById(id, true).suit == card.suit
      end)

      if chouliInVoid then
        cards = { chouliInVoid }
      else
        cards = room:getCardsFromPileByRule(".|.|" .. card:getSuitString() .. "|.|" .. name, 1, "allPiles")
      end
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, shuli.name, nil, false, player)
    end
  end,
})

return shuli
