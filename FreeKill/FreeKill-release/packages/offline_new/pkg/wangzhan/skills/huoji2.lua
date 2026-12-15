
local huoji = fk.CreateSkill {
  name = "wzzz2__huoji",
}

Fk:loadTranslationTable{
  ["wzzz2__huoji"] = "火计",
  [":wzzz2__huoji"] = "你可以将一张红色牌当【火攻】使用。"..
  "你的【火攻】改为你展示目标角色一张手牌，然后你可以弃置一张与此牌颜色相同的手牌对其造成1点火焰伤害。",

  ["#wzzz2__huoji"] = "火计：你可以将一张红色牌当【火攻】使用",

  ["$wzzz2__huoji1"] = "火计诱敌，江水助势。",
  ["$wzzz2__huoji2"] = "火烧赤壁，曹贼必败。",
}

huoji:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "fire_attack",
  prompt = "#wzzz2__huoji",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("fire_attack")
    card.skillName = huoji.name
    card:addSubcard(cards[1])
    return card
  end,
})

huoji:addEffect(fk.PreCardEffect, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(huoji.name) and data.from == player and data.card.trueName == "fire_attack"
  end,
  on_refresh = function(self, event, target, player, data)
    data:changeCardSkill("wzzz__huoji_skill")
  end,
})

return huoji
