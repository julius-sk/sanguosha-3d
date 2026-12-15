local tongye = fk.CreateSkill {
  name = "wzzz__tongye",
  tags = { Skill.Lord, Skill.Compulsory },
  related_skills = { "ex__yingzi", "guzheng" }
}

Fk:loadTranslationTable{
  ["wzzz__tongye"] = "统业",
  [":wzzz__tongye"] = "主公技，锁定技，首轮开始时，你获得〖英姿〗和〖固政〗；首轮结束时，你失去〖英姿〗和〖固政〗。",

  ["$wzzz__tongye1"] = "上下一心，君臣同志。",
  ["$wzzz__tongye2"] = "胸有天下者，必可得其国。",
}

tongye:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tongye.name) and player.room:getBanner("RoundCount") == 1
  end,
  on_use = function (self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "ex__yingzi|guzheng")
  end,
})

tongye:addEffect(fk.RoundEnd, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tongye.name) and player.room:getBanner("RoundCount") == 1
  end,
  on_use = function (self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "-ex__yingzi|-guzheng")
  end,
})

return tongye
