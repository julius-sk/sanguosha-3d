-- General: tj098__moguanyu (魔关羽)  Skill: tj098__wushen (武神)
-- adapted from shzl/god/skills/wushen.lua
local wushen = fk.CreateSkill {
  name = "tj098__wushen",
  tags = {Skill.Compulsory},
}

Fk:loadTranslationTable{
  ["tj098__wushen"] = "武神",
  [":tj098__wushen"] = "锁定技，你的♥手牌视为无距离限制的【杀】。",

}

wushen:addEffect("filter", {
  card_filter = function(self, to_select, player)
    return player:hasSkill(wushen.name) and to_select.suit == Card.Heart and
      table.contains(player:getCardIds("h"), to_select.id)
  end,
  view_as = function(self, player, to_select)
    local card = Fk:cloneCard("slash", Card.Heart, to_select.number)
    card.skillName = wushen.name
    return card
  end,
})
wushen:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return player:hasSkill(wushen.name) and card and card.trueName == "slash" and card.suit == Card.Heart
  end,
})

return wushen
