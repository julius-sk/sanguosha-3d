local baixiang = fk.CreateSkill {
  name = "ofl__baixiang",
}

Fk:loadTranslationTable{
  ["ofl__baixiang"] = "败降",
  [":ofl__baixiang"] = "其他角色于其出牌阶段内使用牌指定你为目标后，你可以摸一张牌并交给其一张牌，其本回合手牌上限-1。"..
  "若如此做，本回合弃牌阶段结束时，若其本阶段弃置了至少两张手牌，其失去1点体力。",

  ["#ofl__baixiang-invoke"] = "败降：你可以摸一张牌并交给 %dest 一张牌，其本回合手牌上限-1",
  ["#ofl__baixiang-give"] = "败降：请交给 %dest 一张牌",
}

baixiang:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and data.to == player and player:hasSkill(baixiang.name) and
      target.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = baixiang.name,
      prompt = "#ofl__baixiang-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, baixiang.name)
    if player:isNude() or target.dead then return end
    local cards = room:askToCards(player, {
      skill_name = baixiang.name,
      include_equip = true,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl__baixiang-give::"..target.id,
      cancelable = false,
    })
    room:addPlayerMark(target, MarkEnum.MinusMaxCardsInTurn, 1)
    room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, baixiang.name, nil, false, player)
  end,
})

baixiang:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if target.phase == Player.Discard and not target.dead and
      player:usedSkillTimes(baixiang.name, Player.HistoryTurn) > 0 then
      local n = 0
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from == target and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand then
                n = n + 1
              end
            end
          end
        end
      end, Player.HistoryPhase)
      return n > 1
    end
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = {target} })
    return true
  end,
  on_use = function (self, event, target, player, data)
    player.room:loseHp(target, 1, baixiang.name, player)
  end,
})

return baixiang
