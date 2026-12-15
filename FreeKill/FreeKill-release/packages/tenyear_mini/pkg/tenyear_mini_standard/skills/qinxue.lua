
local qinxue = fk.CreateSkill{
  name = "ty_m__qinxue",
  tags = { Skill.Wake },
  related_skills = { "gongxin" }
}

Fk:loadTranslationTable{
  ["ty_m__qinxue"] = "勤学",
  [":ty_m__qinxue"] = "觉醒技，准备阶段，若你的手牌数比你的体力值多2或更多，你减1点体力上限，然后获得技能〖攻心〗，且你本回合使用牌无次数限制。",

  ["$ty_m__qinxue1"] = "",
  ["$ty_m__qinxue2"] = "",
}

qinxue:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qinxue.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(qinxue.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:getHandcardNum() - player.hp > 1
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "gongxin")
    if player.dead then return end
    room:setPlayerMark(player, "ty_m__qinxue-turn", 1)
  end,
})

qinxue:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getMark("ty_m__qinxue-turn") > 0 and card
  end,
})

return qinxue
