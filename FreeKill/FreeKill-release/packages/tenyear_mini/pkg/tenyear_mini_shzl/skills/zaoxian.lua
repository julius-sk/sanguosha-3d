
local zaoxian = fk.CreateSkill {
  name = "ty_m__zaoxian",
  tags = { Skill.Wake },
  related_skills = { "jixi" },
}

Fk:loadTranslationTable{
  ["ty_m__zaoxian"] = "凿险",
  [":ty_m__zaoxian"] = "觉醒技，准备阶段，若“田”的数量大于等于3，你减1点体力上限，从牌堆顶增加两张“田”，然后获得〖急袭〗。",

  ["$ty_m__zaoxian1"] = "屯田日久，当建奇功！",
  ["$ty_m__zaoxian2"] = "开辟险路，奇袭敌军！",
}

zaoxian:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zaoxian.name) and
      player:usedSkillTimes(zaoxian.name, Player.HistoryGame) == 0 and
      player.phase == Player.Start
  end,
  can_wake = function(self, event, target, player, data)
    return #player:getPile("dengai_field") > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    player:addToPile("dengai_field", room:getNCards(2), true, zaoxian.name, player)
    if player.dead then return end
    room:handleAddLoseSkills(player, "jixi")
  end,
})

return zaoxian
