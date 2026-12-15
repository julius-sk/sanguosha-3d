local huamao = fk.CreateSkill{
  name = "mini__huamao",
}

Fk:loadTranslationTable{
  ["mini__huamao"] = "画猫",
  [":mini__huamao"] = "每个你获得过牌的阶段结束时，你可以摸一张牌，若你本阶段未获得过与此牌花色相同的牌，你可以重复此流程，"..
  "否则你弃置本阶段获得的所有牌，若你以此法弃置牌后手牌数为全场最多，此技能本轮失效。",

  ["#mini__huamao-invoke"] = "画猫：是否摸一张牌？若花色重复则弃置本阶段获得的所有牌（已获得花色：%arg）",

  ["$mini__huamao1"] = "以我的强大，没有人是对手。",
  ["$mini__huamao2"] = "实力不足，简直是笑话。",
}

huamao:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huamao.name) and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.to == player and move.toArea == Card.PlayerHand then
            return true
          end
        end
      end, Player.HistoryPhase) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local suits = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            table.insertIfNeed(suits, info.beforeCard:getSuitString(true))
          end
        end
      end
    end, Player.HistoryPhase)
    table.removeOne(suits, "log_nosuit")
    return room:askToSkillInvoke(player, {
      skill_name = huamao.name,
      prompt = "#mini__huamao-invoke:::"..table.concat(table.map(suits, function (s)
        return Fk:translate(s)
      end), ""),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    while not player.dead do
      local cards = player:drawCards(1, huamao.name)
      if player.dead then return end
      if #cards > 0 then
        local suits = {}
        room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
          for _, move in ipairs(e.data) do
            if move.to == player and move.toArea == Card.PlayerHand then
              for _, info in ipairs(move.moveInfo) do
                if not table.contains(cards, info.cardId) then
                  table.insertIfNeed(suits, info.beforeCard:getSuitString(true))
                end
              end
            end
          end
        end, Player.HistoryPhase)
        table.removeOne(suits, "log_nosuit")
        if table.find(cards, function (id)
          return table.contains(suits, Fk:getCardById(id):getSuitString(true))
        end) then
          break
        else
          for _, id in ipairs(cards) do
            table.insertIfNeed(suits, Fk:getCardById(id):getSuitString(true))
          end
          table.removeOne(suits, "log_nosuit")
          if not room:askToSkillInvoke(player, {
            skill_name = huamao.name,
            prompt = "#mini__huamao-invoke:::"..table.concat(table.map(suits, function (s)
              return Fk:translate(s)
            end), ""),
          }) then
            return
          end
        end
      end
    end
    local cards = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end
    end, Player.HistoryPhase)
    room:throwCard(cards, huamao.name, player, player)
    if not player.dead and
      table.every(room.alive_players, function (p)
        return player:getHandcardNum() >= p:getHandcardNum()
      end) then
      room:invalidateSkill(player, huamao.name, "-round")
    end
  end,
})

return huamao
