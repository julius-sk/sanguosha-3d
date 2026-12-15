
local yajiao = fk.CreateSkill{
  name = "ty_m__yajiao",
}

Fk:loadTranslationTable{
  ["ty_m__yajiao"] = "涯角",
  [":ty_m__yajiao"] = "当你于回合外使用或打出牌时，你可以展示牌堆顶的一张牌，将之交给任意一名角色。若你使用或打出的牌为红色，你摸一张牌。",

  ["$ty_m__yajiao1"] = "",
  ["$ty_m__yajiao2"] = "",
}

local spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yajiao.name) and
      player.room.current ~= player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getNCards(1)
    room:turnOverCardsFromDrawPile(player, cards, yajiao.name)
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      max_num = 1,
      min_num = 1,
      prompt = "#yajiao-card:::"..Fk:getCardById(cards[1]):toLogString(),
      skill_name = yajiao.name,
      cancelable = false,
    })[1]
    room:obtainCard(to, cards, true, fk.ReasonGive, player, yajiao.name)
    if data.card.color == Card.Red and not player.dead then
      player:drawCards(1, yajiao.name)
    end
  end,
}

yajiao:addEffect(fk.CardUsing, spec)
yajiao:addEffect(fk.CardResponding, spec)

return yajiao
