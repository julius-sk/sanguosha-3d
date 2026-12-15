local wd__zongqin = fk.CreateSkill {
  name = "wd__zongqin"
}

Fk:loadTranslationTable{
  ['wd__zongqin'] = '纵擒',
  [':wd__zongqin'] = '出牌阶段限一次，你可以将一张♠牌当【欲擒故纵】使用。',
}

wd__zongqin:addEffect('viewas', {
  anim_type = "offensive",
  pattern = "wd_let_off_enemy",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).suit == Card.Spade
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("wd_let_off_enemy")
    card.skillName = wd__zongqin.name
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_response = function(self, player, response)
    return not response and player.phase == Player.Play and player:usedSkillTimes(wd__zongqin.name, Player.HistoryPhase) == 0
  end,
})

return wd__zongqin
