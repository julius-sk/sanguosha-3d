
local ganlin = fk.CreateSkill {
  name = "ofl_evil__ganlin",
}

Fk:loadTranslationTable{
  ["ofl_evil__ganlin"] = "甘霖",
  [":ofl_evil__ganlin"] = "出牌阶段限一次，你可以令两名角色交换其装备区里的牌。",

  ["#ofl_evil__ganlin"] = "甘霖：令两名角色交换其装备区里的牌",
}

ganlin:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_evil__ganlin",
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(ganlin.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return true
    elseif #selected == 1 then
      return not (#to_select:getCardIds("e") == 0 and #selected[1]:getCardIds("e") == 0)
    end
  end,
  on_use = function(self, room, effect)
    room:swapAllCards(effect.from, effect.tos, ganlin.name, "e")
  end,
})

return ganlin
