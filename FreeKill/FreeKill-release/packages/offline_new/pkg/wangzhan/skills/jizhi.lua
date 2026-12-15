
local jizhi = fk.CreateSkill{
  name = "wzzz__jizhi",
}

Fk:loadTranslationTable{
  ["wzzz__jizhi"] = "集智",
  [":wzzz__jizhi"] = "当你使用一张非转化锦囊牌时，你可以摸一张牌且本回合手牌上限+1。",

  ["$wzzz__jizhi1"] = "木鸟振翅，明智聚心。",
  ["$wzzz__jizhi2"] = "内质雍容，其魅不减。",
}

jizhi:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jizhi.name) and
      data.card.type == Card.TypeTrick and not data.card:isConverted()
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 1)
    player:drawCards(1, jizhi.name)
  end,
})

local AI = Fk.Ltk.AI
jizhi:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return jizhi
