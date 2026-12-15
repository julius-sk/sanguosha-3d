local wd__juedao = fk.CreateSkill {
  name = "wd__juedao"
}

Fk:loadTranslationTable{
  ['wd__juedao'] = '绝道',
  [':wd__juedao'] = '①出牌阶段，你可以弃置一张手牌，横置武将牌。<br>②若你处于连环状态，你至其他角色、其他角色至你的距离各+1。',
}

wd__juedao:addEffect('active', {
  anim_type = "defensive",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:currentRoom():getCardArea(to_select) ~= Card.PlayerEquip
  end,
  on_use = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    room:throwCard(effect.cards, wd__juedao.name, player, player)
    if not player.chained then
      player:setChainState(true)
    end
  end,
})

wd__juedao:addEffect('distance', {
  correct_func = function(self, from, to)
    if (from:hasSkill(wd__juedao) and from.chained) or (to:hasSkill(wd__juedao) and to.chained) then
      return 1
    end
    return 0
  end,
})

return wd__juedao
