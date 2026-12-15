
local niepan = fk.CreateSkill{
  name = "wzzz__niepan",
  tags = { Skill.Limited },
  related_skills = { "wzzz__bazhen", "wzzz2__huoji", "ol_ex__kanpo" },
}

Fk:loadTranslationTable {
  ["wzzz__niepan"] = "涅槃",
  [":wzzz__niepan"] = "限定技，当你处于濒死状态时，你可以弃置区域里的所有牌，然后复原你的武将牌，"..
  "摸三张牌，将体力回复至3点，然后你获得〖八阵〗、〖火计〗、〖看破〗中的一个。",

  ["#wzzz__niepan-choice"] = "涅槃：选择获得一项技能",

  ["$wzzz__niepan1"] = "等待，是为再次飞翔！",
  ["$wzzz__niepan2"] = "九天之志，展翅翱翔！",
}

niepan:addEffect(fk.AskForPeaches, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(niepan.name) and player.dying and
      player:usedSkillTimes(niepan.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:throwAllCards("hej", niepan.name)
    if player.dead then return false end
    player:reset()
    if player.dead then return false end
    player:drawCards(3, niepan.name)
    if player.dead then return false end
    if player:isWounded() then
      room:recover{
        who = player,
        num = math.min(3, player.maxHp) - player.hp,
        recoverBy = player,
        skillName = niepan.name,
      }
      if player.dead then return false end
    end
    local wolong_skills = { "wzzz__bazhen", "wzzz2__huoji", "ol_ex__kanpo" }
    local choices = table.filter(wolong_skills, function (skill_name)
      return not player:hasSkill(skill_name, true)
    end)
    if #choices == 0 then return false end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = niepan.name,
      prompt = "#wzzz__niepan-choice",
      detailed = true,
      all_choices = wolong_skills,
    })
    room:handleAddLoseSkills(player, choice)
  end,
})

return niepan