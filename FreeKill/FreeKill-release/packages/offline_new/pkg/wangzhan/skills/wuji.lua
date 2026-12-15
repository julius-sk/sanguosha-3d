
local wuji = fk.CreateSkill{
  name = "wzzz__wuji",
  tags = { Skill.Wake },
  related_skills = { "wzzz__yanyue", "ex__wusheng" }
}

Fk:loadTranslationTable{
  ["wzzz__wuji"] = "武继",
  [":wzzz__wuji"] = "觉醒技，结束阶段，若你于此回合内造成过至少3点伤害，你加1点体力上限并回复1点体力，然后选择一项："..
  "1.获得〖偃月〗，失去〖虎啸〗并摸两张牌，然后可以弃置你装备区里的武器牌；2.获得〖武圣〗并摸一张牌。",

  ["wzzz__wuji_yanyue"] = "获得“偃月”，失去“虎啸”，摸两张牌",
  ["wzzz__wuji_wusheng"] = "获得“武圣”，摸一张牌",
  ["#wzzz__wuji-discard"] = "武继：是否弃置你装备区的武器牌？",

  ["$wzzz__wuji1"] = "来吧，青龙偃月刀！",
  ["$wzzz__wuji2"] = "家门绝学，今尽数学成，可报血仇！",
}

wuji:addEffect(fk.EventPhaseStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wuji.name) and player.phase == Player.Finish and
      player:usedSkillTimes(wuji.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    local n = 0
    player.room.logic:getActualDamageEvents(1, function(e)
      local damage = e.data
      n = n + damage.damage
      return n > 2
    end, Player.HistoryTurn)
    return n > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = wuji.name,
    }
    if player.dead then return end
    local choice = room:askToChoice(player, {
      skill_name = wuji.name,
      choices = { "wzzz__wuji_yanyue", "wzzz__wuji_wusheng" },
    })
    if choice == "wzzz__wuji_yanyue" then
      room:handleAddLoseSkills(player, "wzzz__yanyue|-ol__huxiao")
      if player.dead then return end
      player:drawCards(2, wuji.name)
      if #player:getEquipCards(Card.SubtypeWeapon) > 0 and
        room:askToSkillInvoke(player, {
          skill_name = wuji.name,
          prompt = "#wzzz__wuji-discard",
        }) then
        room:throwCard(player:getEquipCards(Card.SubtypeWeapon), wuji.name, player, player)
      end
    else
      room:handleAddLoseSkills(player, "ex__wusheng")
      if player.dead then return end
      player:drawCards(1, wuji.name)
    end
  end,
})

return wuji
