
local zhanshen = fk.CreateSkill {
  name = "wzzz2__zhanshen",
  tags = { Skill.Wake },
  related_skills = { "wzzz__mashu", "wzzz__shenji" }
}

Fk:loadTranslationTable{
  ["wzzz2__zhanshen"] = "战神",
  [":wzzz2__zhanshen"] = "觉醒技，准备阶段，若你已受伤且场上存活人数小于5，你减1点体力上限，并可以弃置装备区里的武器牌，"..
  "然后获得〖马术〗和〖神戟〗。",

  ["#wzzz2__zhanshen-discard"] = "战神：是否弃置你装备区的武器牌？",
}

zhanshen:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhanshen.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(zhanshen.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:isWounded() and #player.room.alive_players < 5
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if #player:getEquipCards(Card.SubtypeWeapon) > 0 and
      room:askToSkillInvoke(player, {
        skill_name = zhanshen.name,
        prompt = "#wzzz2__zhanshen-discard",
      }) then
      room:throwCard(player:getEquipCards(Card.SubtypeWeapon), zhanshen.name, player, player)
    end
    if not player.dead then
      room:handleAddLoseSkills(player, "wzzz__mashu|wzzz__shenji")
    end
  end,
})

return zhanshen
