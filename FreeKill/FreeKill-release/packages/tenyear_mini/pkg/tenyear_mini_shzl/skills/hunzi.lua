
local hunzi = fk.CreateSkill{
  name = "ty_m__hunzi",
  tags = { Skill.Wake },
  related_skills = { "ty_m__yingzi", "ty_m__yinghun" }
}

Fk:loadTranslationTable{
  ["ty_m__hunzi"] = "魂姿",
  [":ty_m__hunzi"] = "觉醒技，准备阶段，若你的体力值小于等于1，你减1点体力上限，然后获得〖英姿〗和〖英魂〗。",

  ["$ty_m__hunzi1"] = "",
  ["$ty_m__hunzi2"] = "",
}

hunzi:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hunzi.name) and
      player:usedSkillTimes(self.name, Player.HistoryGame) == 0 and
      player.phase == Player.Start
  end,
  can_wake = function(self, event, target, player, data)
    return player.hp <= 1
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "ty_m__yingzi|ty_m__yinghun")
  end,
})

return hunzi
