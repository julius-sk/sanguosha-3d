
local jiancheng = fk.CreateSkill {
  name = "wzzz__jiancheng",
  related_skills = { "wzzz__shouyu" },
}

Fk:loadTranslationTable{
  ["wzzz__jiancheng"] = "坚城",
  [":wzzz__jiancheng"] = "若本局为团队模式，亮将后，你可以失去〖镇卫〗，获得〖守御〗。",

  ["#wzzz__jiancheng-invoke"] = "坚城：是否失去“镇卫”，获得“守御”？",
}

jiancheng:addEffect(fk.GamePrepared, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiancheng.name) and
      (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode")) and
      player:hasSkill("wzzz__zhenwei", true)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiancheng.name,
      prompt = "#wzzz__jiancheng-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "-wzzz__zhenwei|wzzz__shouyu")
  end,
})

return jiancheng
