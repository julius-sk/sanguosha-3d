
local jumeng = fk.CreateSkill {
  name = "jumeng",
}

Fk:loadTranslationTable{
  ["jumeng"] = "举盟",
  [":jumeng"] = "一名角色回合结束时，若其手牌数或体力值为全场最高，你可以选择任意名本回合获得过牌的角色，"..
  "这些角色依次可以将一张手牌当【杀】使用，因此造成伤害的【杀】置入牌堆底，使用【杀】且未造成伤害的角色摸一张牌。",

  ["#jumeng-choose"] = "举盟：令任意名角色可以将一张手牌当【杀】使用",
  ["#jumeng-use"] = "举盟：你可以将一张手牌当【杀】使用，若未造成伤害则摸一张牌",

  ["$jumeng1"] = "",
  ["$jumeng2"] = "",
}

jumeng:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jumeng.name) and not target.dead and
      (table.every(player.room:getAlivePlayers(false), function(p)
        return target:getHandcardNum() >= p:getHandcardNum()
      end) or
      table.every(player.room:getAlivePlayers(false), function(p)
        return target.hp >= p.hp
      end)) and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.to and move.toArea == Card.PlayerHand and not move.to:isKongcheng() then
            return true
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.to and move.toArea == Card.PlayerHand and not move.to:isKongcheng() then
          table.insertIfNeed(targets, move.to)
        end
      end
    end, Player.HistoryTurn)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = #targets,
      prompt = "#jumeng-choose",
      skill_name = jumeng.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead and #p:getHandlyIds() > 0 then
        local use = room:askToUseVirtualCard(p, {
          name = "slash",
          skill_name = jumeng.name,
          prompt = "#jumeng-use",
          cancelable = true,
          extra_data = {
            bypass_times = true,
            extraUse = true,
          },
          card_filter = {
            n = 1,
            cards = p:getHandlyIds(),
          },
          skip = true,
        })
        if use then
          room:useCard(use)
          if not use.damageDealt and not p.dead then
            p:drawCards(1, jumeng.name)
          end
        end
      end
    end
  end,
})

jumeng:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and data.card and
      table.contains(data.card.skillNames, jumeng.name) and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function (self, event, target, player, data)
    player.room:moveCards{
      ids = Card:getIdList(data.card),
      from = nil,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonJustMove,
      skillName = jumeng.name,
      drawPilePosition = -1,
      moveVisible = true,
    }
  end,
})

return jumeng
