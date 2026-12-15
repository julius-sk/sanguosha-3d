
local zhujing_viewas = fk.CreateSkill {
  name = "zhujing_viewas&",
}

Fk:loadTranslationTable{
  ["zhujing_viewas&"] = "注经",
  [":zhujing_viewas&"] = "你可以将手牌中的【闪】当【无懈可击】使用。",

  ["#zhujing_viewas"] = "注经：你可以将手牌中的【闪】当【无懈可击】使用",
}

zhujing_viewas:addEffect("viewas", {
  anim_type = "control",
  pattern = "nullification",
  prompt = "#zhujing_viewas",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = "jink|.|.|hand",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("nullification")
    card.skillName = "zhujing"
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_nullification = function (self, player, data)
    return not player:isKongcheng()
  end,
})

return zhujing_viewas
