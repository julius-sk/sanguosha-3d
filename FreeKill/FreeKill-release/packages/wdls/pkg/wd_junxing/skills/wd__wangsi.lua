local wd__wangsi = fk.CreateSkill {
  name = "wd__wangsi"
}

Fk:loadTranslationTable{
  ['wd__wangsi'] = '忘死',
  ['@wd__wangsi-turn'] = '忘死',
  [':wd__wangsi'] = '锁定技，当你于一名角色的出牌阶段内扣减体力前，若你体力值为1，防止之；此回合结束后，你失去等量的体力。',
}

wd__wangsi:addEffect(fk.BeforeHpChanged, {
  global = false,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__wangsi.name) and player.hp == 1 and data.num < 0 and
      player.room.current and player.room.current.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@wd__wangsi-turn", -data.num)
    return true
  end,
})

wd__wangsi:addEffect(fk.EventPhaseChanging, {
  global = false,
  can_trigger = function(self, event, target, player, data)
    return data.to == Player.NotActive and player:usedSkillTimes(wd__wangsi.name, Player.HistoryTurn) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke("wd__wangsi")
    room:notifySkillInvoked(player, "wd__wangsi", "negative")
    room:loseHp(player, player:getMark("@wd__wangsi-turn"), wd__wangsi.name)
  end,
})

return wd__wangsi
