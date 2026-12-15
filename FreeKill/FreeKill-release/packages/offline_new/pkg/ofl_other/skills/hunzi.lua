
local hunzi = fk.CreateSkill {
  name = "ofl_ex__hunzi",
  tags = { Skill.Wake },
  related_skills = { "ex__yingzi", "yinghun" }
}

Fk:loadTranslationTable{
  ["ofl_ex__hunzi"] = "魂姿",
  [":ofl_ex__hunzi"] = "觉醒技，你的体力首次变为1时，你加1点体力上限并获得〖英姿〗和〖英魂〗。",
}

hunzi:addEffect(fk.HpChanged, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(hunzi.name) and
      player.hp == 1 and player:usedSkillTimes(hunzi.name, Player.HistoryGame) == 0
  end,
  can_wake = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "ex__yingzi|yinghun")
  end,
})

return hunzi
