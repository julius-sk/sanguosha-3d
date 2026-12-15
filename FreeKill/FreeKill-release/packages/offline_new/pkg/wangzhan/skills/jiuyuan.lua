
local jiuyuan = fk.CreateSkill{
  name = "wzzz__jiuyuan",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["wzzz__jiuyuan"] = "救援",
  [":wzzz__jiuyuan"] = "主公技，当其他吴势力角色使用【桃】时，你可以摸一张牌。其他吴势力角色对你使用【桃】时，你可以额外回复1点体力。",

  ["#wzzz__jiuyuan-draw"] = "救援：你可以摸一张牌",
  ["#wzzz__jiuyuan-recover"] = "救援：你可以额外回复1点体力",

  ["$wzzz__jiuyuan1"] = "多谢爱卿了。",
  ["$wzzz__jiuyuan2"] = "贤臣良将在，我心安已。",
}

jiuyuan:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(jiuyuan.name) and
      target.kingdom == "wu" and data.card.trueName == "peach"
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiuyuan.name,
      prompt = "#wzzz__jiuyuan-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jiuyuan.name)
  end,
})

jiuyuan:addEffect(fk.PreHpRecover, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiuyuan.name) and
      data.card and data.card.trueName == "peach" and
      data.recoverBy and data.recoverBy.kingdom == "wu" and data.recoverBy ~= player
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiuyuan.name,
      prompt = "#wzzz__jiuyuan-recover",
    })
  end,
  on_use = function(self, event, target, player, data)
    data:changeRecover(1)
  end,
})

return jiuyuan
