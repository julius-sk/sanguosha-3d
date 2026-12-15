
local zili = fk.CreateSkill {
  name = "wzzz__zili",
  tags = { Skill.Wake },
  related_skills = { "paiyi" },
}

Fk:loadTranslationTable{
  ["wzzz__zili"] = "自立",
  [":wzzz__zili"] = "觉醒技，准备阶段，若“权”的数量不小于3，你减1点体力上限并获得〖排异〗，然后回复1点体力或摸两张牌，"..
  "然后<a href=':wzzz__quanji_inner'>修改〖权计〗</a>。",

  ["$wzzz__zili1"] = "功高名盛，安得善终，唯自立也！",
  ["$wzzz__zili2"] = "今奉郭皇后遗诏，起兵讨伐司马乱臣。"
}

zili:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zili.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(zili.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return #player:getPile("zhonghui_quan") > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "paiyi")
    if player.dead then return end
    local choices = { "draw2" }
    if player:isWounded() then
      table.insert(choices, "recover")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = zili.name,
    })
    if choice == "draw2" then
      player:drawCards(2, zili.name)
    else
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = zili.name,
      }
    end
    if player:hasSkill("wzzz__quanji", true) then
      room:setPlayerMark(player, "wzzz__quanji", 1)
    end
  end,
})

return zili
