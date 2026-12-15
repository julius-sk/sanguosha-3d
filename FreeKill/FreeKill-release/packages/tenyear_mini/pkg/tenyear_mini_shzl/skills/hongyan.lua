
local hongyan = fk.CreateSkill {
  name = "ty_m__hongyan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ty_m__hongyan"] = "红颜",
  [":ty_m__hongyan"] = "锁定技，你的♠牌或你的♠判定牌花色视为<font color='red'>♥</font>。"..
  "你的装备区有牌时，你摸牌阶段多摸一张牌且手牌上限+2。",

  ["$ty_m__hongyan1"] = "",
  ["$ty_m__hongyan2"] = "",
}

hongyan:addEffect("filter", {
  card_filter = function(self, to_select, player, isJudgeEvent)
    return to_select.suit == Card.Spade and player:hasSkill(hongyan.name) and
      (table.contains(player:getCardIds("he"), to_select.id) or isJudgeEvent)
  end,
  view_as = function (self, player, card)
    return Fk:cloneCard(card.name, Card.Heart, card.number)
  end,
})

hongyan:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(hongyan.name) and
      #player:getCardIds("e") > 0
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1
  end,
})

hongyan:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(hongyan.name) and #player:getCardIds("e") > 0 then
      return 2
    end
  end,
})

return hongyan
