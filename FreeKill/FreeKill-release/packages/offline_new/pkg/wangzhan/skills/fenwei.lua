
local fenwei = fk.CreateSkill{
  name = "wzzz__fenwei",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__fenwei"] = "奋威",
  [":wzzz__fenwei"] = "限定技，当一张锦囊牌指定多个目标后，你可以令此牌对其中任意个目标无效。首轮结束时，若〖奋威〗已发动，你复原此技能。",

  ["#wzzz__fenwei-choose"] = "奋威：你可以令此%arg对任意个目标无效",

  ["$wzzz__fenwei1"] = "看我力挽狂澜！",
  ["$wzzz__fenwei2"] = "汝等小计，吾可轻易破之！",
}

fenwei:addEffect(fk.TargetSpecified, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fenwei.name) and
      data.card.type == Card.TypeTrick and data.firstTarget and #data.use.tos > 1 and
      player:usedSkillTimes(fenwei.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = data.use.tos,
      min_num = 1,
      max_num = #data.use.tos,
      prompt = "#wzzz__fenwei-choose:::"..data.card:toLogString(),
      skill_name = fenwei.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(event:getCostData(self).tos)
  end,
})

fenwei:addEffect(fk.RoundEnd, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(fenwei.name, true) and player.room:getBanner("RoundCount") == 1 and
      player:usedSkillTimes(fenwei.name, Player.HistoryGame) > 0
  end,
  on_refresh = function (self, event, target, player, data)
    player:setSkillUseHistory(fenwei.name, 0, Player.HistoryGame)
  end,
})

return fenwei
