local wd_fuman = fk.CreateSkill {
  name = "wd__fuman"
}

Fk:loadTranslationTable{
  ['wd__fuman&'] = '抚蛮',
  ['wd__fuman'] = '抚蛮',
  [':wd__fuman&'] = '出牌阶段限一次，你可以将一张【杀】交给马忠，摸一张牌。',
}

wd_fuman:addEffect('active', {
  name = "wd__fuman&",
  anim_type = "support",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(wd_fuman.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).trueName == "slash"
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player.id and Fk:currentRoom():getPlayerById(to_select):hasSkill(wd_fuman.name)
  end,
  on_use = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    local target = room:getPlayerById(effect.tos[1])
    room:obtainCard(target, effect.cards[1], false, fk.ReasonGive)
    player:drawCards(1, wd_fuman.name)
  end,
})

return wd_fuman
