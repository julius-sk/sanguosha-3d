local tongli = fk.CreateSkill {
  name = "sxfy__tongli",
}

Fk:loadTranslationTable{
  ["sxfy__tongli"] = "同礼",
  [":sxfy__tongli"] = "每阶段限一次，当你于出牌阶段内使用牌指定目标后，若你本阶段已使用的牌数等于场上牌的花色数，" ..
  "你可以令此牌额外结算一次。",

  ["@sxfy__tongli-phase"] = "同礼",
}

tongli:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tongli.name) and player.phase == Player.Play and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      data.firstTarget and player:usedSkillTimes(tongli.name, Player.HistoryPhase) == 0 then
      local room = player.room
      local suits = {}
      for _, p in ipairs(room:getAlivePlayers(false)) do
        for _, id in ipairs(p:getCardIds("ej")) do
          table.insertIfNeed(suits, Fk:getCardById(id).suit)
        end
      end
      table.removeOne(suits, Card.NoSuit)
      return #suits == #player.room.logic:getEventsByRule(GameEvent.UseCard, 5, function (e)
        if e.id <= player.room.logic:getCurrentEvent().id then
          return e.data.from == player
        end
      end, nil, Player.HistoryPhase)
    end
  end,
  on_use = function(self, event, target, player, data)
    data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
  end,
})

tongli:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tongli.name, true) and player.phase == Player.Play
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@sxfy__tongli-phase", 1)
  end,
})

tongli:addAcquireEffect(function (self, player, is_start)
  if player.phase == Player.Play then
    local room = player.room
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      if e.data.from == player then
        room:addPlayerMark(player, "@sxfy__tongli-phase", 1)
      end
    end, Player.HistoryPhase)
  end
end)

tongli:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@sxfy__tongli-phase", 0)
end)

return tongli
