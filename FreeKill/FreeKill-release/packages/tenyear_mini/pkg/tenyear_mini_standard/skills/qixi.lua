
local qixi = fk.CreateSkill {
  name = "ty_m__qixi",
}

Fk:loadTranslationTable{
  ["ty_m__qixi"] = "奇袭",
  [":ty_m__qixi"] = "你可以将黑色牌当【过河拆桥】使用，若你因此弃置的牌与此【过河拆桥】花色相同，则你摸一张牌。",

  ["#ty_m__qixi"] = "奇袭：将一张黑色牌当【过河拆桥】使用",

  ["$ty_m__qixi1"] = "",
  ["$ty_m__qixi2"] = "",
}

qixi:addEffect("viewas", {
  anim_type = "control",
  pattern = "dismantlement",
  prompt = "#ty_m__qixi",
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
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return data.from == player and table.contains(data.card.skillNames, qixi.name) and
      not player.dead and data.extra_data and data.extra_data.dismantlement_card and
      data.card:compareSuitWith(Fk:getCardById(data.extra_data.dismantlement_card))
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, qixi.name)
  end,
})

return qixi
