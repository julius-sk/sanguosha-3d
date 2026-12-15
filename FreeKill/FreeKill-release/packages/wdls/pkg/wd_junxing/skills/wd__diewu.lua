local wd__diewu = fk.CreateSkill {
  name = "wd__diewu"
}

Fk:loadTranslationTable{
  ['wd__diewu'] = '蝶舞',
  [':wd__diewu'] = '出牌阶段，你可以将一张【杀】交给一名其他角色，若你于此阶段内首次如此做，你摸一张牌。',
}

wd__diewu:addEffect('active', {
  anim_type = "support",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).trueName == "slash"
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player.id
  end,
  on_use = function(wd__diewu, room, effect)
    local player = room:getPlayerById(effect.from)
    local target = room:getPlayerById(effect.tos[1])
    room:obtainCard(target, Fk:getCardById(effect.cards[1]), false, fk.ReasonGive)
    if player:usedSkillTimes(wd__diewu.name, Player.HistoryPhase) == 1 then
      player:drawCards(1, wd__diewu.name)
    end
  end,
})

return wd__diewu
