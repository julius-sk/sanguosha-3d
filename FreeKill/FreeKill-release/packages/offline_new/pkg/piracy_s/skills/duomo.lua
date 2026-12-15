local duomo = fk.CreateSkill {
  name = "ofl__duomo",
  tags = { Skill.Limited },
  related_skills = { "ofl__daojue" },
}

Fk:loadTranslationTable{
  ["ofl__duomo"] = "堕魔",
  [":ofl__duomo"] = "限定技，当你进入濒死状态时，你可以将体力回复至你的手牌数，然后获得技能〖道绝〗。",
}

duomo:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duomo.name) and
      player.hp < 1 and not player:isKongcheng() and
      player:usedSkillTimes(duomo.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:recover{
      who = player,
      num = player:getHandcardNum() - player.hp,
      recoverBy = player,
      skillName = duomo.name,
    }
    if not player.dead then
      room:handleAddLoseSkills(player, "ofl__daojue")
    end
  end,
})

return duomo
