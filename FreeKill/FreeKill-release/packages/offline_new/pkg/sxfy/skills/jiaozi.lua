local jiaozi = fk.CreateSkill {
  name = "sxfy__jiaozi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["sxfy__jiaozi"] = "骄恣",
  [":sxfy__jiaozi"] = "锁定技，当你每回合首次造成伤害时，若你为手牌数最多的角色，则此伤害+1。",
}

jiaozi:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(jiaozi.name) and
      player:usedSkillTimes(jiaozi.name) == 0 and
      table.every(player.room.alive_players, function(p)
        return player:getHandcardNum() >= p:getHandcardNum()
      end) and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player
      end) == 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return jiaozi
