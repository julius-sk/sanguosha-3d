local wd__juntun = fk.CreateSkill {
  name = "wd__juntun"
}

Fk:loadTranslationTable{
  ['wd__juntun'] = '军屯',
  ['#wd__juntun-prompt'] = '军屯：你可以重铸装备牌',
  [':wd__juntun'] = '出牌阶段，你可以重铸装备牌。',
}

wd__juntun:addEffect('active', {
  anim_type = "drawcard",
  card_num = 1,
  target_num = 0,
  prompt = "#wd__juntun-prompt",
  can_use = function(self, player)
    return not player:isNude()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  on_use = function(self, room, effect)
    room:recastCard(effect.cards, room:getPlayerById(effect.from), wd__juntun.name)
  end,
})

return wd__juntun
