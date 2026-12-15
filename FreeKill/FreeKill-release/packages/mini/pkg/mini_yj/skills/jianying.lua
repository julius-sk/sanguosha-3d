local jianying = fk.CreateSkill {
  name = "mini__jianying",
}

Fk:loadTranslationTable{
  ["mini__jianying"] = "渐营",
[":mini__jianying"] = "当你于出牌阶段内使用牌时，若此牌与你于此阶段内使用的上一张牌点数或花色相同，你可以摸一张牌。"..
  "出牌阶段限一次，你可以选择一种花色，令你此阶段内使用的下一张基本或锦囊牌视为此花色。",

  ["@mini__jianying_record-phase"] = "渐营",
  ["#mini__jianying-active"] = "渐营：选择一种花色，令你此阶段内使用的下一张基本或锦囊牌视为此花色",
  ["@mini__jianying_suit-phase"] = "渐营视为",

  ["$mini__jianying1"] = "敌营虽然势小，但万不可急图。",
  ["$mini__jianying2"] = "吾军势大，更应步步为营。",
}

local suits = { "log_spade", "log_club", "log_heart", "log_diamond" }

jianying:addEffect("active", {
  prompt = "#mini__jianying-active",
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_num = 0,
  target_num = 0,
  interaction = UI.ComboBox { choices = suits },
  on_use = function (self, room, effect)
    local player = effect.from
    local choice = self.interaction.data
    room:sendLog{
      type = "#Choice",
      from = player.id,
      arg = choice,
    }
    room:setPlayerMark(player, "@mini__jianying_suit-phase", choice)
  end
})

jianying:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return player == target and
      player:getMark("@mini__jianying_suit-phase") ~= 0 and
      (data.card:isCommonTrick() or data.card.type == Card.TypeBasic)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local choice = player:getMark("@mini__jianying_suit-phase")
    local suit = table.indexOf(suits, choice)
    local color = 2 - suit % 2
    room:setPlayerMark(player, "@mini__jianying_suit-phase", 0)
    local card = Fk:cloneCard(data.card.name, data.card.suit, data.card.number)
    for k, v in pairs(data.card) do
      if card[k] == nil then
        card[k] = v
      end
    end
    if data.card:isVirtual() then
      card.subcards = data.card.subcards
    else
      card.id = data.card.id
    end
    card.skillNames = data.card.skillNames
    card.skillName = jianying.name
    card.suit = suit
    card.color = color
    data.card = card
  end,
})

jianying:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return data.from == player and player.phase == Player.Play and
      (data.extra_data or {}).mini__jianying_triggerable and player:hasSkill(jianying.name)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jianying.name)
  end,
})

jianying:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(jianying.name, true) and player.phase == Player.Play
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if data.card:getSuitString() == player:getMark("mini__jianying_suit-phase") or
        (data.card.number == player:getMark("mini__jianying_number-phase") and data.card.number ~= 0) then
      data.extra_data = data.extra_data or {}
      data.extra_data.mini__jianying_triggerable = true
    end
    if data.card.suit == Card.NoSuit then
      room:setPlayerMark(player, "mini__jianying_suit-phase", 0)
    else
      room:setPlayerMark(player, "mini__jianying_suit-phase", data.card:getSuitString())
    end
    room:setPlayerMark(player, "mini__jianying_number-phase", data.card.number)
    room:setPlayerMark(player, "@mini__jianying_record-phase", {data.card:getSuitString(true), data.card:getNumberStr()})
  end,
})

jianying:addLoseEffect(function(self, player)
  local room = player.room
  room:setPlayerMark(player, "mini__jianying_used-phase", 0)
  room:setPlayerMark(player, "mini__jianying_suit-phase", 0)
  room:setPlayerMark(player, "mini__jianying_number-phase", 0)
  room:setPlayerMark(player, "@mini__jianying_record-phase", 0)
end)

return jianying
