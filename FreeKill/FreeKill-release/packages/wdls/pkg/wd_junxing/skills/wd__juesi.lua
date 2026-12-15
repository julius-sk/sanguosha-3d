local wd__juesi = fk.CreateSkill {
  name = "wd__juesi"
}

Fk:loadTranslationTable{
  ['wd__juesi'] = '决死',
  [':wd__juesi'] = '锁定技，你除【杀】、【桃】、【酒】以外的基本牌均视为【杀】。',
}

wd__juesi:addEffect('filter', {
  anim_type = "offensive",
  card_filter = function(self, player, to_select)
    return player:hasSkill(wd__juesi.name) and to_select.type == Card.TypeBasic and
      not table.contains({"slash", "peach", "analeptic"}, to_select.trueName)
  end,
  view_as = function(self, player, to_select)
    return Fk:cloneCard("slash", to_select.suit, to_select.number)
  end,
})

return wd__juesi
