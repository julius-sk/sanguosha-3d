local fuyuan = fk.CreateSkill {
  name = "mini__fuyuan",
  tags = { Skill.Wake },
  related_skills = { "mini__tujing" },
}

Fk:loadTranslationTable{
  ["mini__fuyuan"] = "伏渊",
  [":mini__fuyuan"] = "觉醒技，准备阶段，若你的<a href='mini_moulue'>谋略值</a>不小于3，你减1点体力上限并回复体力至体力上限，"..
  "然后获得技能〖图荆〗。",

  ["$mini__fuyuan1"] = "",
  ["$mini__fuyuan2"] = "",
}

fuyuan:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyuan.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(fuyuan.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:getMark("@mini_moulue") > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    if player:isWounded() then
      room:recover{
        who = player,
        num = player:getLostHp(),
        recoverBy = player,
        skillName = fuyuan.name,
      }
      if player.dead then return end
    end
    room:handleAddLoseSkills(player, "mini__tujing")
  end,
})

return fuyuan
