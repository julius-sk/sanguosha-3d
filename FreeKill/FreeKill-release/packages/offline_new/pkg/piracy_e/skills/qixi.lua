local qixi = fk.CreateSkill {
  name = "ofl_ex2__qixi",
}

Fk:loadTranslationTable{
  ["ofl_ex2__qixi"] = "奇袭",
  [":ofl_ex2__qixi"] = "你可以将一张黑色牌当【过河拆桥】使用，当你因此失去最后一张手牌时，你摸两张牌。",

  ["#ofl_ex2__qixi"] = "奇袭：将一张黑色牌当【过河拆桥】使用，若为最后一张手牌则摸两张牌",

  ["$ofl_ex2__qixi1"] = "",
  ["$ofl_ex2__qixi2"] = "",
}

qixi:addEffect("viewas", {
  anim_type = "control",
  pattern = "dismantlement",
  prompt = "#ofl_ex2__qixi",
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
  before_use = function (self, player, use)
    if not player:isKongcheng() and
      table.every(player:getCardIds("h"), function (id)
        return table.contains(use.card.subcards, id)
      end) then
      player:drawCards(2, qixi.name)
    end
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
})

return qixi
