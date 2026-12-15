
local kuangmo = fk.CreateSkill{
  name = "sxfy__kuangmo",
}

Fk:loadTranslationTable{
  ["sxfy__kuangmo"] = "狂魔",
  [":sxfy__kuangmo"] = "准备阶段，你可以<a href='#RuMoDesc'><font color='red'>入魔</font></a>，"..
  "入魔后你每回合首次造成和受到的伤害+1。",

  ["#sxfy__kuangmo-invoke"] = "狂魔：你可以入魔，每回合首次造成和受到的伤害+1",
}

kuangmo:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(kuangmo.name) and player.phase == Player.Start and
      not player:hasSkill("#rumo", true)
  end,
  on_use = function (self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "#rumo", nil, false, true)
  end,
})

kuangmo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill("#rumo", true) and
      player:usedSkillTimes(kuangmo.name, Player.HistoryGame) > 0 then
      local damage_events = player.room.logic:getEventsOfScope(GameEvent.Damage, 1, function(e)
        return e.data.from == player
      end, Player.HistoryTurn)
      return #damage_events > 0 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

kuangmo:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill("#rumo", true) and
      player:usedSkillTimes(kuangmo.name, Player.HistoryGame) > 0 then
      local damage_events = player.room.logic:getEventsOfScope(GameEvent.Damage, 1, function(e)
        return e.data.to == player
      end, Player.HistoryTurn)
      return #damage_events > 0 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

kuangmo:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return kuangmo
