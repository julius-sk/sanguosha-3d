local shangjue = fk.CreateSkill {
  name = "sxfy__shangjue",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["sxfy__shangjue"] = "殇决",
  [":sxfy__shangjue"] = "限定技，当你进入濒死状态时，你可以将体力回复至上限，然后你可失去“铿锵”令此技能视为未发动过。",

  ["#sxfy__shangjue-refresh"] = "殇决：你可以失去“铿锵”令此技能视为未发动过",
}

shangjue:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player.hp < 1 and
      player:hasSkill(shangjue.name) and
      player:usedSkillTimes(shangjue.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = shangjue.name
    local room = player.room
    if player.hp < player.maxHp then
      room:recover{
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = skillName,
      }
    end

    if
      player:hasSkill("sxfy__kengqiang", true) and
      room:askToSkillInvoke(player, { skill_name = skillName, prompt = "#sxfy__shangjue-refresh" })
    then
      room:handleAddLoseSkills(player, "-sxfy__kengqiang")
      player:clearSkillHistory(skillName)
    end
  end,
})

return shangjue
