
local conghui = fk.CreateSkill {
  name = "conghui",
}

Fk:loadTranslationTable{
  ["conghui"] = "聪慧",
  [":conghui"] = "你使用一张牌时，若此牌花色是本回合第一次被使用，你可以摸一张牌。每个回合结束时，若本回合已有4种花色的牌被使用过，你摸两张牌。",

  ["$conghui1"] = "我有一个计划，一个大计划。",
  ["$conghui2"] = "小猪猪，打人是不对的。",
}

conghui:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(conghui.name) then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        return e.data.card:compareSuitWith(data.card)
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, conghui.name)
  end,
})

conghui:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(conghui.name) then
      local suits = {}
      player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        table.insertIfNeed(suits, e.data.card.suit)
      end, Player.HistoryTurn)
      table.removeOne(suits, Card.NoSuit)
      return #suits == 4
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, conghui.name)
  end,
})

local AI = Fk.Ltk.AI
conghui:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return conghui
