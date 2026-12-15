local jijiu = fk.CreateSkill {
  name = "ty_m__jijiu",
}

Fk:loadTranslationTable{
  ["ty_m__jijiu"] = "急救",
  [":ty_m__jijiu"] = "你的回合外，你可以将一张红色牌当【桃】使用。"..
  "若此牌为<font color='red'>♥</font>基本牌，则回复值+1。",

  ["#ty_m__jijiu"] = "急救：将一张红色牌当【桃】使用，若为<font color='red'>♥</font>基本牌则回复值+1",

  ["$ty_m__jijiu1"] = "",
  ["$ty_m__jijiu2"] = "",
}

jijiu:addEffect("viewas", {
  anim_type = "support",
  pattern = "peach",
  prompt = "#ty_m__jijiu",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).color == Card.Red
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("peach")
    c.skillName = jijiu.name
    c:addSubcard(cards[1])
    return c
  end,
  before_use = function (self, player, use)
    if use.card.suit == Card.Heart and Fk:getCardById(use.card.subcards[1]).type == Card.TypeBasic then
      use.additionalRecover = 1
    end
  end,
  enabled_at_play = Util.FalseFunc,
  enabled_at_response = function(self, player, response)
    return not response and Fk:currentRoom().current ~= player
  end,
})

return jijiu
