
local fanghun = fk.CreateSkill {
  name = "mobile__fanghun",
}

Fk:loadTranslationTable{
  ["mobile__fanghun"] = "芳魂",
  [":mobile__fanghun"] = "你每回合首次使用基本牌后，获得1个“梅影”标记；"..
  "你可以移去1个“梅影”标记，发动〖龙胆〗并摸一张牌。",

  ["$mobile__fanghun1"] = "我命不休，父志永继。",
  ["$mobile__fanghun2"] = "父亲教导，我一刻未忘。",
}

fanghun:addEffect("viewas", {
  pattern = "slash,jink",
  prompt = "#fanghun",
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 1,
      min_num = 1,
      pattern = "slash,jink",
    }
    if card_name == "slash" then
      vs_pattern.pattern = "jink"
    elseif card_name == "jink" then
      vs_pattern.pattern = "slash"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local _c = Fk:getCardById(cards[1])
    local c
    if _c.trueName == "slash" then
      c = Fk:cloneCard("jink")
    elseif _c.name == "jink" then
      c = Fk:cloneCard("slash")
    else
      return
    end
    c.skillNames = c.skillNames or {}
    table.insert(c.skillNames, fanghun.name)
    table.insert(c.skillNames, "longdan")
    c:addSubcard(cards[1])
    return c
  end,
  before_use = function(self, player)
    player.room:removePlayerMark(player, "@meiying", 1)
  end,
  after_use = function (self, player, use)
    if not player.dead then
      player:drawCards(1, fanghun.name)
    end
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@meiying") > 0
  end,
  enabled_at_response = function(self, player, response)
    return player:getMark("@meiying") > 0
  end,
})

fanghun:addEffect(fk.CardUseFinished, {
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(fanghun.name) and
      data.card.type == Card.TypeBasic then
      local record = player:getMark("mobile__fanghun1-turn")
      if record == 0 then
        player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
          if e.data.from == player and e.data.card.type == Card.TypeBasic then
            record = e.id
            player.room:setPlayerMark(player, "mobile__fanghun1-turn", e.id)
            return true
          end
        end, Player.HistoryTurn)
      end
      return record == player.room.logic:getCurrentEvent().id
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@meiying", 1)
  end,
})

--[[
fanghun:addEffect(fk.TargetConfirmed, {
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(fanghun.name) and
      data.card.type == Card.TypeBasic then
      local record = player:getMark("mobile__fanghun2-turn")
      if record == 0 then
        player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
          if table.contains(e.data.tos, player) and e.data.card.type == Card.TypeBasic then
            record = e.id
            player.room:setPlayerMark(player, "mobile__fanghun2-turn", e.id)
            return true
          end
        end, Player.HistoryTurn)
      end
      return record == player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true).id
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@meiying", 1)
  end,
})]]

fanghun:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@meiying", 0)
end)

return fanghun
