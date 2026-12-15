local shutui = fk.CreateSkill {
  name = "shutui",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["shutui"] = "纾隤",
  [":shutui"] = "限定技，出牌阶段，你可以令一名角色不能成为其他角色使用普通锦囊牌的目标，直到其下次回复体力或你死亡后。",

  ["#shutui-active"] = "纾隤：你可令一名角色不能成为其他角色的普通锦囊牌的目标，直到其造成伤害或你死亡",
  ["@@shutui"] = "纾隤",

  ["$shutui1"] = "若纵此权臣，汉室必将覆灭！",
  ["$shutui2"] = "事败不过一死，功成可再兴国祚！",
}

shutui:addEffect("active", {
  prompt = "#shutui-active",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(shutui.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    room:setPlayerMark(effect.tos[1], "@@shutui", effect.from.id)
  end,
})

shutui:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return to and to:getMark("@@shutui") ~= 0 and from ~= to and card:isCommonTrick()
  end,
})

shutui:addEffect(fk.HpRecover, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@shutui") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@shutui", 0)
  end,
})

shutui:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return player:getMark("@@shutui") == target.id
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@shutui", 0)
  end,
})

return shutui
