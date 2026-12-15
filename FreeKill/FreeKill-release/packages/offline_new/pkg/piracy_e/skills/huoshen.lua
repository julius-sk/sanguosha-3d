local huoshen = fk.CreateSkill {
  name = "ofl__huoshen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__huoshen"] = "火神",
  [":ofl__huoshen"] = "锁定技，防止你受到的火焰伤害；回合结束时，若你本回合造成过火焰伤害，你回复1点体力。",
}

huoshen:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huoshen.name) and data.damageType == fk.FireDamage
  end,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
  end,
})

huoshen:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huoshen.name) and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player and e.data.damageType == fk.FireDamage
      end, Player.HistoryTurn) > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = huoshen.name,
    }
  end,
})

return huoshen
