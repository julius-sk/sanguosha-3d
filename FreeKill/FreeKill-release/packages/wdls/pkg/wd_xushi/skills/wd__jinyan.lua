local wd__jinyan = fk.CreateSkill {
  name = "wd__jinyan"
}

Fk:loadTranslationTable{
  ['wd__jinyan'] = '噤言',
  [':wd__jinyan'] = '锁定技，你的体力值不大于2时，你的黑色锦囊牌视为【杀】。',
}

wd__jinyan:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, player, to_select)
    return player:hasSkill(wd__jinyan) and player.hp < 3 and to_select.type == Card.TypeTrick and to_select.color == Card.Black
  end,
  view_as = function(self, player, to_select)
    return Fk:cloneCard("slash", to_select.suit, to_select.number)
  end,
})

wd__jinyan:addEffect(fk.HpChanged, {
  can_refresh = function(self, event, target, player, data)
    return player == target and player:hasSkill(wd__jinyan, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player:filterHandcards()
  end,
})

return wd__jinyan
