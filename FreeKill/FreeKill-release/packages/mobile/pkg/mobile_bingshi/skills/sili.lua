
local sili = fk.CreateSkill {
  name = "sili",
}

Fk:loadTranslationTable{
  ["sili"] = "死励",
  [":sili"] = "你的体力值每回合首次变化后，可以选择一项：1.获得一张【杀】（使用时不能被响应）；2.下个摸牌阶段摸牌数+1。"..
  "背水：你的下个回合开始时，失去1点体力。",

  ["#sili-invoke"] = "死励：你可以选择一项",
  ["sili_slash"] = "获得一张不能被响应的【杀】",
  ["sili_draw"] = "下个摸牌阶段摸牌数+1",
  ["sili_beishui"] = "背水：下个回合开始时失去1点体力",
  ["@@sili-inhand"] = "死励",

  ["$sili1"] = "",
  ["$sili2"] = "",
}

sili:addEffect(fk.HpChanged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(sili.name) and
      data.num ~= 0 and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
      local hpchange_events = player.room.logic:getEventsOfScope(GameEvent.ChangeHp, 1, function (e)
        return e.data.who == player and e.data.num ~= 0
      end, Player.HistoryTurn)
      return #hpchange_events == 1 and hpchange_events[1].data == data
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "sili_slash", "sili_draw", "sili_beishui" },
      skill_name = sili.name,
      prompt = "#sili-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice ~= "sili_draw" then
      local card = room:getCardsFromPileByRule("slash")
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, sili.name, nil, false, player, "@@sili-inhand")
      if player.dead then return end
    end
    if choice ~= "sili_slash" then
      room:addPlayerMark(player, "sili_draw", 1)
    end
    if choice == "sili_beishui" then
      local id = 0
      local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if turn_event then
        id = turn_event.id
      end
      room:addTableMark(player, "sili_beishui", id)
    end
  end,
})

sili:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and
      data.card:getMark("@@sili-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive()
  end,
})

sili:addEffect(fk.DrawNCards, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("sili_draw") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.n = data.n + player:getMark("sili_draw")
    player.room:setPlayerMark(player, "sili_draw", 0)
  end,
})

sili:addEffect(fk.TurnStart, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and
      table.find(player:getTableMark("sili_beishui"), function (id)
        return id < player.room.logic:getCurrentEvent().id
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local id = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true).id
    local n = #player:getTableMark("sili_beishui")
    if table.contains(player:getTableMark("sili_beishui"), id) then
      n = n - 1
      room:setPlayerMark(player, "sili_beishui", { id })
    else
      room:setPlayerMark(player, "sili_beishui", 0)
    end
    for _ = 1, n do
      room:loseHp(player, 1, sili.name)
      if player.dead then return end
    end
  end,
})

return sili
