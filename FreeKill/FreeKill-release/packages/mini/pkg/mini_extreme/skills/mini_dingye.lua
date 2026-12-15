local miniDingye = fk.CreateSkill {
  name = "mini__dingye"
}

Fk:loadTranslationTable{
  ["mini__dingye"] = "鼎业",
  [":mini__dingye"] = "结束阶段，你回复X点体力。（X为此回合受到过伤害的其他角色数）",

  ["$mini__dingye1"] = "凭三江之固，以观天下成败！",
  ["$mini__dingye2"] = "吾志岂安于此，当在天下万方！",
}

miniDingye:addEffect(fk.EventPhaseStart, {
  can_trigger = function (self, event, target, player, data)
    if not (target == player and player:hasSkill(miniDingye.name) and player.phase == Player.Finish and player:isWounded()) then
      return false
    end

    return #player.room.logic:getActualDamageEvents(1, function(e)
      return e.data.to ~= player
    end) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    room.logic:getActualDamageEvents(1, function(e)
      local victim = e.data.to
      if victim ~= player then
        table.insertIfNeed(targets, victim)
      end
      return false
    end)

    room:recover{
      from = player,
      who = player,
      num = #targets,
      reason = miniDingye.name,
    }
  end
})

return miniDingye
