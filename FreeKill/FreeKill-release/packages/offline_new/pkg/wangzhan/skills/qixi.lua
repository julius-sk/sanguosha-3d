
local qixi = fk.CreateSkill {
  name = "wzzz__qixi",
}

Fk:loadTranslationTable{
  ["wzzz__qixi"] = "奇袭",
  [":wzzz__qixi"] = "你可以将一张黑色牌当【过河拆桥】使用，若你因此弃置的牌与此牌花色相同，你复原〖奋威〗。",

  ["#wzzz__qixi"] = "奇袭：将一张黑色牌当【过河拆桥】使用",

  ["$wzzz__qixi1"] = "出其不意，方能挫敌锐气！",
  ["$wzzz__qixi2"] = "攻城掠地之时，宜快宜猛！",
}

qixi:addEffect("viewas", {
  anim_type = "control",
  pattern = "dismantlement",
  prompt = "#wzzz__qixi",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|black",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("dismantlement")
    c.skillName = qixi.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
})

qixi:addEffect(fk.CardEffectFinished, {
  can_refresh = function (self, event, target, player, data)
    return data.from == player and table.contains(data.card.skillNames, qixi.name) and
      player:hasSkill("wzzz__fenwei", true) and
      player:usedSkillTimes("wzzz__fenwei", Player.HistoryGame) > 0 and
      data.extra_data and data.extra_data.dismantlement_card and
      data.card:compareSuitWith(Fk:getCardById(data.extra_data.dismantlement_card))
  end,
  on_refresh = function (self, event, target, player, data)
    player:setSkillUseHistory("wzzz__fenwei", 0, Player.HistoryGame)
  end,
})

return qixi
