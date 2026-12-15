
local duyong = fk.CreateSkill {
  name = "duyong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["duyong"] = "独勇",
  [":duyong"] = "锁定技，你每回合首次造成或受到伤害后，摸两张牌并展示一种花色的所有手牌，这些牌不受〖骁决〗限制，且于你的回合结束时弃置这些牌。",

  ["#duyong-choice"] = "独勇：展示一种花色的手牌，这些牌不受“骁决”限制，且于你的回合结束时弃置",
  ["@@duyong-inhand"] = "独勇",

  ["$duyong1"] = "",
  ["$duyong2"] = "",
}

local U = require "packages.utility.utility"

local spec = {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(duyong.name) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function(e)
        return event == fk.Damage and e.data.from == player or e.data.to == player
      end, Player.HistoryTurn)
      return #damage_events == 1 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, duyong.name)
    if player:isKongcheng() then return end
    local listNames = { "log_spade", "log_club", "log_heart", "log_diamond" }
    local listCards = { {}, {}, {}, {} }
    for _, id in ipairs(player:getCardIds("h")) do
      local suit = Fk:getCardById(id).suit
      if suit ~= Card.NoSuit then
        table.insertIfNeed(listCards[suit], id)
      end
    end
    if table.every(listCards, function(v)
      return #v == 0
    end) then return end
    local choices = U.askForChooseCardList(room, player, listNames, listCards, 1, 1, duyong.name, "#duyong-choice", false, false)
    local cards = listCards[table.indexOf(listNames, choices[1])]
    for _, id in ipairs(cards) do
      room:setCardMark(Fk:getCardById(id), "@@duyong-inhand", 1)
    end
    player:showCards(cards)
  end,
}
duyong:addEffect(fk.Damage, spec)
duyong:addEffect(fk.Damaged, spec)

duyong:addEffect(fk.TurnEnd, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(duyong.name) and
      table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id):getMark("@@duyong-inhand") > 0 and not player:prohibitDiscard(id)
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@duyong-inhand") > 0 and not player:prohibitDiscard(id)
    end)
    room:throwCard(cards, duyong.name, player, player)
  end,
})

return duyong
