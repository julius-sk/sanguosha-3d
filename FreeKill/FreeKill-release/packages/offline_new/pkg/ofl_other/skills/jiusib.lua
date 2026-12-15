
local jiusib = fk.CreateSkill {
  name = "jiusib",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["jiusib"] = "纠思",
  [":jiusib"] = "<a href='ctzy__confront'>对弈技</a>，当你进入濒死状态时，你可以失去一个其他技能，若如此做，你可以对你发动一次〖追忆〗。",

  ["#jiusib-choice"] = "纠思：你可以失去一个其他技能，然后可以对自己发动“追忆”",
  ["#jiusib-zhuiyi"] = "纠思：是否对自己发动“追忆”？",
}

jiusib:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiusib.name) and
      #player.room:getAlivePlayers(false) == 2 and #player:getSkillNameList() > 1
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = player:getSkillNameList()
    table.removeOne(choices, jiusib.name)
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = jiusib.name,
      prompt = "#jiusib-choice",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:handleAddLoseSkills(player, "-"..choice)
    if player.dead then return end
    if room:askToSkillInvoke(player, {
      skill_name = "zhuiyi",
      prompt = "#jiusib-zhuiyi",
    }) then
      player:broadcastSkillInvoke("zhuiyi")
      room:notifySkillInvoked(player, "zhuiyi", "support")
      player:drawCards(3, "zhuiyi")
      if not player.dead then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = "zhuiyi",
        }
      end
    end
  end,
})

return jiusib
