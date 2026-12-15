local ranjin = fk.CreateSkill{
  name = "ofl__ranjin",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__ranjin"] = "燃尽",
  [":ofl__ranjin"] = "限定技，回合结束时，你可以进行一个使用牌无次数限制的额外回合，此回合结束时，若你杀死了其他角色，你须重新发动此技能，"..
  "若你没有杀死其他角色，你死亡。",

  ["#ofl__ranjin-invoke"] = "燃尽：进行一个使用牌无次数限制的额外回合，若额外回合杀死角色则重复执行，否则你死亡！",
}

ranjin:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead then
      if player:getCurrentExtraTurnReason() == ranjin.name then
        return true
      else
        return player:hasSkill(ranjin.name) and player:usedSkillTimes(ranjin.name, Player.HistoryGame) == 0
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player:getCurrentExtraTurnReason() == ranjin.name then
      return true
    else
      return player.room:askToSkillInvoke(player, {
        skill_name = ranjin.name,
        prompt = "#ofl__ranjin-invoke",
      })
    end
  end,
  on_use = function(self, event, target, player, data)
    if player:getCurrentExtraTurnReason() == ranjin.name then
      if #player.room.logic:getEventsOfScope(GameEvent.Death, 1, function (e)
        return e.data.killer == player and e.data.who ~= player
      end, Player.HistoryTurn) > 0 then
        player:gainAnExtraTurn(true, ranjin.name)
      else
        player.room:killPlayer{ who = player }
      end
    else
      player:gainAnExtraTurn(true, ranjin.name)
    end
  end,
})

ranjin:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player and player:getCurrentExtraTurnReason() == ranjin.name
  end,
})

return ranjin
