
local duane = fk.CreateSkill {
  name = "duane",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["duane"] = "断恶",
  [":duane"] = "锁定技，你登场时将手牌摸至十张。敌方角色的弃牌阶段结束时，若其此阶段弃置了黑色牌，则该角色失去1点体力。",
}

duane:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(duane.name) and
      data.num < 10
  end,
  on_use = function (self, event, target, player, data)
    data.num = 10
  end,
})

duane:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(duane.name) and target:isEnemy(player) and target.phase == Player.Discard and
      not target.dead and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from == target and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if info.beforeCard.color == Card.Black and
                (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
                return true
              end
            end
          end
        end
      end, Player.HistoryPhase) > 0
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    player.room:loseHp(target, 1, duane.name, player)
  end,
})

return duane
