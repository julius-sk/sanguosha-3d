local zili = fk.CreateSkill{
  name = "ofl_wenxin__zili",
  tags = { Skill.Wake },
  related_skills = { "ofl_wenxin__paiyi" },
}

Fk:loadTranslationTable{
  ["ofl_wenxin__zili"] = "自立",
  [":ofl_wenxin__zili"] = "觉醒技，准备阶段，若你有至少三张“心”，你减1点体力上限，然后获得〖排异〗。",
}

zili:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zili.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(zili.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return #player:getPile("zhonghui_heart") > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "ofl_wenxin__paiyi")
  end,
})

return zili
