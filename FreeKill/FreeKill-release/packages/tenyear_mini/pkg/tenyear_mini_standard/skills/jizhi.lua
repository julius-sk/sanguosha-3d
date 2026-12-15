
local jizhi = fk.CreateSkill {
  name = "ty_m__jizhi",
}

Fk:loadTranslationTable {
  ["ty_m__jizhi"] = "集智",
  [":ty_m__jizhi"] = "当你使用锦囊牌时，你可以摸一张牌。若此牌为基本牌且在你的回合内，则你本回合手牌上限+1（每回合最多+5）。",

  ["$ty_m__jizhi1"] = "",
  ["$ty_m__jizhi2"] = "",
}

jizhi:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jizhi.name) and data.card.type == Card.TypeTrick and
        not data.card:isConverted()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:drawCards(1)
    if #cards == 0 then return false end
    local card = Fk:getCardById(cards[1])
    if card.type == Card.TypeBasic and not player.dead and room:getCurrent() == player and
      player:getMark("ty_m__jizhi-turn") < 5 then
      room:addPlayerMark(player, "ty_m__jizhi-turn", 1)
    end
  end,
})

jizhi:addEffect("maxcards", {
  correct_func = function (self, player)
    return player:getMark("ty_m__jizhi-turn")
  end,
})

local AI = Fk.Ltk.AI
jizhi:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return jizhi
