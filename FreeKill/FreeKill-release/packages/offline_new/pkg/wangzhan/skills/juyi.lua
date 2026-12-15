
local juyi = fk.CreateSkill{
  name = "wzzz__juyi",
  tags = { Skill.Wake },
  related_skills = { "benghuai", "wzzz__weizhong" },
}

Fk:loadTranslationTable{
  ["wzzz__juyi"] = "举义",
  [":wzzz__juyi"] = "觉醒技，准备阶段，若你的体力上限大于场上角色数，你将手牌摸至体力上限，获得〖崩坏〗和〖威重〗，"..
  "并<a href=':wzzz__gongao_inner'>修改〖功獒〗</a>。",

  ["$wzzz__juyi"] = "窥伺神器者，诞必除之！",
}

juyi:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juyi.name) and player.phase == Player.Start and
      player:usedSkillTimes(juyi.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player.maxHp > #player.room.alive_players
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "wzzz__gongao", 1)
    local n = player.maxHp - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, juyi.name)
      if player.dead then return end
    end
    room:handleAddLoseSkills(player, "benghuai|wzzz__weizhong")
  end,
})

return juyi
