
local cujun = fk.CreateSkill {
  name = "cujun",
}

Fk:loadTranslationTable{
  ["cujun"] = "促军",
  [":cujun"] = "弃牌阶段结束时，你可以选择一名角色，令其攻击范围内的所有角色同时选择一项："..
  "1.交给其一张牌；2.令其下个出牌阶段出【杀】的次数+1。然后若其手牌数小于你，其获得你此阶段弃置的伤害牌。",

  ["#cujun-choose"] = "促军：选择一名角色，令其攻击范围内的角色选择交给其一张牌或令其出【杀】次数+1",
  ["#cujun-give"] = "促军：交给 %dest 一张牌，或点“取消”令其下个出牌阶段出【杀】次数+1",

  ["$cujun1"] = "",
  ["$cujun2"] = "",
}

cujun:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(cujun.name) and player.phase == Player.Discard
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      skill_name = cujun.name,
      prompt = "#cujun-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return to:inMyAttackRange(p)
    end)
    if #targets > 0 then
      local result = room:askToJointCards(player, {
        players = targets,
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = cujun.name,
        prompt = "#cujun-give::"..to.id,
        cancelable = true,
      })
      local moves = {}
      for p, ids in pairs(result) do
        if #ids > 0 then
          table.insert(moves, {
            ids = ids,
            from = p,
            to = to,
            toArea = Card.PlayerHand,
            moveReason = fk.ReasonGive,
            skillName = cujun.name,
            proposer = p,
          })
        else
          room:addPlayerMark(to, cujun.name, 1)
        end
      end
      if next(moves) then
        room:moveCards(table.unpack(moves))
      end
    end
    if to:getHandcardNum() < player:getHandcardNum() and not to.dead then
      local ids = {}
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(room.discard_pile, info.cardId) and
                Fk:getCardById(info.cardId).damage_type ~= nil then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          end
        end
      end, Player.HistoryPhase)
      room:moveCardTo(ids, Card.PlayerHand, to, fk.ReasonJustMove, cujun.name, nil, true, to)
    end
  end,
})

cujun:addEffect(fk.EventPhaseStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      player:getMark(cujun.name) > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, MarkEnum.SlashResidue.."-phase", player:getMark(cujun.name))
    room:setPlayerMark(player, cujun.name, 0)
  end,
})

return cujun
