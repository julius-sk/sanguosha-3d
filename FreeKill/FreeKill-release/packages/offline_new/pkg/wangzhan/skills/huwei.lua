
local huwei = fk.CreateSkill {
  name = "wzzz__huwei",
  related_skills = { "wzzz__zhongyi" },
}

Fk:loadTranslationTable{
  ["wzzz__huwei"] = "虎威",
  [":wzzz__huwei"] = "若本局为团队模式，亮将后，你可以失去〖义绝〗，获得〖忠义〗。",

  ["#wzzz__huwei-invoke"] = "虎威：是否失去“义绝”，获得“忠义”？",
}

huwei:addEffect(fk.GamePrepared, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huwei.name) and
      (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode")) and
      player:hasSkill("ex__yijue", true)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = huwei.name,
      prompt = "#wzzz__huwei-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "-ex__yijue|wzzz__zhongyi")
  end,
})

return huwei
