
local hongju = fk.CreateSkill {
  name = "ty_m__hongju",
  tags = { Skill.Wake },
  related_skills = { "ty_m__qingce" },
}

Fk:loadTranslationTable{
  ["ty_m__hongju"] = "鸿举",
  [":ty_m__hongju"] = "觉醒技，准备阶段，若“荣”的数量大于等于3，则你扣减1点体力上限，并获得技能〖清侧〗。",

  ["$ty_m__hongju1"] = "一举拿下，鸿途可得。",
  ["$ty_m__hongju2"] = "鸿飞荣升，举重若轻。",
}

hongju:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hongju.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(hongju.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return #player:getPile("$guanqiujian__glory") > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    --player:addToPile("$guanqiujian__glory", room:getNCards(2), false, hongju.name)
    --if player.dead then return end
    room:handleAddLoseSkills(player, "ty_m__qingce")
  end,
})

return hongju
