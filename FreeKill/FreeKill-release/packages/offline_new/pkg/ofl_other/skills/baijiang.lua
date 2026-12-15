local baijiang = fk.CreateSkill{
  name = "baijiang",
  tags = { Skill.Wake },
  related_skills = { "yexin" },
}

Fk:loadTranslationTable{
  ["baijiang"] = "拜将",
  [":baijiang"] = "觉醒技，准备阶段，若你的装备区里有至少三张牌，你加1点体力上限，然后失去〖争功〗和〖权计〗并获得〖野心〗。",
}

baijiang:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baijiang.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(baijiang.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return #player:getCardIds("e") > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "-zhenggong|-ofl_wenxin__quanji|yexin")
  end,
})

return baijiang
