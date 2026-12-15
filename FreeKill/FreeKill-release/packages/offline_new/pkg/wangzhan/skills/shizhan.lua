
local shizhan = fk.CreateSkill{
  name = "wzzz__shizhan",
}

Fk:loadTranslationTable{
  ["wzzz__shizhan"] = "势斩",
  [":wzzz__shizhan"] = "出牌阶段限两次，你可以选择一名本回合未被此技能选择过的其他角色，其视为对你使用一张【决斗】。",

  ["#wzzz__shizhan"] = "势斩：令一名其他角色视为对你使用【决斗】",

  ["$wzzz__shizhan1"] = "待我斩杀此人，再来饮宴不迟。",
  ["$wzzz__shizhan2"] = "太师勿忧，小将定斩此人之首！",
}

shizhan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wzzz__shizhan",
  times = function (self, player)
    return player.phase == Player.Play and
      2 - player:usedSkillTimes(shizhan.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(shizhan.name, Player.HistoryPhase) < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not table.contains(player:getTableMark("wzzz__shizhan-turn"), to_select) and
      not to_select:isProhibited(player, Fk:cloneCard("duel", nil, nil, shizhan.name))
  end,
  target_num = 1,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "wzzz__shizhan-turn", target)
    room:useVirtualCard("duel", nil, target, player, shizhan.name, true)
  end,
})

return shizhan
