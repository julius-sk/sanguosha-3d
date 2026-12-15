local zhuguo = fk.CreateSkill {
  name = "sxfy__zhuguo",
}

Fk:loadTranslationTable{
  ["sxfy__zhuguo"] = "助国",
  [":sxfy__zhuguo"] = "出牌阶段限一次，你可以令一名角色将手牌摸至两张。",

  ["#sxfy__zhuguo"]= "助国：令一名角色将手牌摸至两张",
}

zhuguo:addEffect("active", {
  anim_type = "support",
  prompt = "#sxfy__zhuguo",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhuguo.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:getHandcardNum() < 2
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]
    target:drawCards(2 - target:getHandcardNum(), zhuguo.name)
  end,
})

return zhuguo
