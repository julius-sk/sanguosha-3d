
local zhenmin = fk.CreateSkill {
  name = "zhenmin",
}

Fk:loadTranslationTable{
  ["zhenmin"] = "赈民",
  [":zhenmin"] = "你每回合首次获得牌时，你可以将等量张牌交给一名其他角色，若其手牌数/体力值不为全场最多，"..
  "则其摸两张牌/回复1点体力；若均为最多，你失去1点体力。",

  ["#zhenmin-invoke"] = "赈民：你可以交给一名其他角色%arg张牌",

  ["$zhenmin1"] = "",
  ["$zhenmin2"] = "",
}

zhenmin:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(zhenmin.name) and not player:isNude() then
      local room = player.room
      local event_id = player:getMark("zhenmin-turn")
      if event_id == 0 then
        room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
          if table.find(e.data, function(move)
            return move.to == player and move.toArea == Card.PlayerHand
          end) then
            event_id = e.id
            room:setPlayerMark(player, "zhenmin-turn", event_id)
            return true
          end
        end, Player.HistoryPhase)
      end
      return event_id == room.logic:getCurrentEvent().id and
        #player.room:getOtherPlayers(player, false) > 0
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        n = n + #move.moveInfo
      end
    end
    if #player:getCardIds("he") < n then return end
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = n,
      max_card_num = n,
      targets = room:getOtherPlayers(player, false),
      pattern = ".",
      skill_name = zhenmin.name,
      prompt = "#zhenmin-invoke:::"..n,
    })
    if #to == 1 and #cards > 0 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = event:getCostData(self).cards or {}
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, zhenmin.name, nil, false, player)
    if player.dead then return end
    local yes1, yes2 = false, false
    for _, p in ipairs(room:getAlivePlayers(false)) do
      if p:getHandcardNum() > to:getHandcardNum() then
        yes1 = true
      end
      if p.hp > to.hp then
        yes2 = true
      end
    end
    if yes1 and not to.dead then
      to:drawCards(2, zhenmin.name)
    end
    if yes2 and not to.dead then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = zhenmin.name
      }
    end
    if not (yes1 or yes2) and not player.dead then
      room:loseHp(player, 1, zhenmin.name, player)
    end
  end,
})

return zhenmin
