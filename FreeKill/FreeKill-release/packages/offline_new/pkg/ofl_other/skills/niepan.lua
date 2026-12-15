local niepan = fk.CreateSkill {
  name = "ofl_ex__niepan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl_ex__niepan"] = "涅槃",
  [":ofl_ex__niepan"] = "限定技，当你处于濒死状态时，你可以摸三张牌，回复至3点体力，然后造成2点火焰伤害；洗牌时，此技能重置。",

  ["#ofl_ex__niepan-choose"] = "涅槃：造成2点火焰伤害！",
}

niepan:addEffect(fk.AskForPeaches, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(niepan.name) and player.dying and
      player:usedSkillTimes(niepan.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, niepan.name)
    if player.dead then return end
    if player.hp < 3 then
      room:recover{
        who = player,
        num = math.min(3, player.maxHp) - player.hp,
        recoverBy = player,
        skillName = niepan.name,
      }
      if player.dead then return end
    end
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl_ex__niepan-choose",
      skill_name = niepan.name,
      cancelable = false,
    })[1]
    room:damage{
      from = player,
      to = to,
      damage = 2,
      damageType = fk.FireDamage,
      skillName = niepan.name,
    }
  end,
})

niepan:addEffect(fk.AfterDrawPileShuffle, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(niepan.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory(niepan.name, 0, Player.HistoryGame)
  end,
})

return niepan
