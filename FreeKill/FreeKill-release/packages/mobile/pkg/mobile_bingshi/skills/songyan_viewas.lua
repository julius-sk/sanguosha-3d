
local songyan_viewas = fk.CreateSkill {
  name = "songyan_viewas&"
}

Fk:loadTranslationTable{
  ["songyan_viewas&"] = "耸言",
  [":songyan_viewas&"] = "你可以将一张本轮弃置颜色的牌当【无懈可击】对吕壹的“耸言”【无中生有】使用。",

  ["#songyan_viewas"] = "耸言：你可以将一张牌当【无懈可击】使用",
}

songyan_viewas:addEffect("viewas", {
  mute = true,
  pattern = "nullification",
  prompt = "#songyan_viewas",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and
      table.contains(player:getTableMark("songyan_activated"), Fk:getCardById(to_select).color)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:cloneCard("nullification", nil, nil, "songyan", cards)
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      (response == nil or player:getMark("songyan_activated") ~= 0) and
      (not player:isNude() or #player:getHandlyIds() > 0)
  end,
  enabled_at_nullification = function (self, player, data)
    return not player:isNude() or #player:getHandlyIds() > 0
  end,
})

songyan_viewas:addEffect(fk.HandleAskForPlayCard, {
  can_refresh = function(self, event, target, player, data)
    if data.afterRequest and (data.extra_data or {}).songyan_effected then
      return player:getMark("songyan_activated") ~= 0
    end
    return player:hasSkill(songyan_viewas.name) and
      Exppattern:Parse(data.pattern):match(Fk:cloneCard("nullification"))
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if data.afterRequest then
      room:setPlayerMark(player, "songyan_activated", 0)
    else
      local colors = {}
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                info.beforeCard.color ~= Card.NoColor then
                table.insertIfNeed(colors, info.beforeCard.color)
              end
            end
            if #colors == 2 then
              return true
            end
          end
        end
      end, Player.HistoryRound)
      if #colors > 0 then
        room:setPlayerMark(player, "songyan_activated", colors)
        data.extra_data = data.extra_data or {}
        data.extra_data.songyan_effected = true
      end
    end
  end,
})

return songyan_viewas
