
local jiezi = fk.CreateSkill{
  name = "ty_m__jiezi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__jiezi"] = "截辎",
  [":ty_m__jiezi"] = "锁定技，一名其他角色跳过摸牌阶段后，你摸一张牌。若你与其距离小于等于1，则额外摸一张牌。",

  ["$ty_m__jiezi1"] = "",
  ["$ty_m__jiezi2"] = "",
}

jiezi:addEffect(fk.EventPhaseSkipped, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiezi.name) and target ~= player and data.phase == Player.Draw and
      player:usedSkillTimes(jiezi.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(player:compareDistance(target, 1, "<=") and 2 or 1, jiezi.name)
  end,
})

return jiezi
