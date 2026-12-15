local talan = fk.CreateSkill{
  name = "mini__talan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__talan"] = "踏澜",
  [":mini__talan"] = "锁定技，你使用于出牌阶段和回合外从牌堆获得的牌无次数限制且不计入次数。" ..
    "你于出牌阶段首次使用武器牌后，此回合你使用的下一张【杀】不可被响应。",

  ["@@mini__talan-inhand"] = "踏澜",
  ["@@mini__talan_slash-turn"] = "踏澜",

  ["$mini__talan1"] = "当铸安澜之功，以复汉室之荣。",
  ["$mini__talan2"] = "云志在平世，何惧瀚海惊澜？",
}

talan:addEffect(fk.AfterCardsMove, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(talan.name) and (player.phase == Player.Play or player.room.current ~= player)
  end,
  on_refresh = function (self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.DrawPile or info.fromArea == Card.Processing then -- 本意龙翊的牌要能踏澜，开摆
            player.room:setCardMark(Fk:getCardById(info.cardId), "@@mini__talan-inhand", 1)
          end
        end
      end
    end
  end
})

talan:addEffect(fk.CardUseFinished, {
  can_trigger = function (self, event, target, player, data)
    if not (player:hasSkill(talan.name) and player.phase == Player.Play
      and data.card.sub_type == Card.SubtypeWeapon and player:usedEffectTimes(self.name, Player.HistoryPhase) == 0) then return end
    local id
    local room = player.room
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if use.card.sub_type == Card.SubtypeWeapon then
        id = e.id
        return true
      end
    end, Player.HistoryTurn)
    return id == room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true).id
  end,
  on_use = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@mini__talan_slash-turn", 1)
  end,
})

talan:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and player:hasSkill(talan.name) and card:getMark("@@mini__talan-inhand") > 0
  end,
})

talan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    if player:hasSkill(talan.name) and data.card:getMark("@@mini__talan-inhand") > 0 then
      data.extraUse = true
    end
    if player:getMark("@@mini__talan_slash-turn") > 0 and data.card.trueName == "slash" then
      player.room:setPlayerMark(player, "@@mini__talan_slash-turn", 0)
      data:setDisresponsive()
    end
  end,
})

return talan
