
local duanliang = fk.CreateSkill{
  name = "ofl_ex__duanliang",
}

Fk:loadTranslationTable{
  ["ofl_ex__duanliang"] = "断粮",
  [":ofl_ex__duanliang"] = "你可以将一张黑色非锦囊牌当无距离限制的【兵粮寸断】使用；若目标手牌数大于你，你摸一张牌。",

  ["#ofl_ex__duanliang"] = "断粮：你可以将一张黑色非锦囊牌当【兵粮寸断】使用",
}

duanliang:addEffect("viewas", {
  anim_type = "control",
  pattern = "supply_shortage",
  prompt = "#ofl_ex__duanliang",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|black|.|.|basic,equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return nil end
    local card = Fk:cloneCard("supply_shortage")
    card.skillName = duanliang.name
    card:addSubcards(cards)
    return card
  end,
  after_use = function (self, player, use)
    if not player.dead and #use.tos > 0 and use.tos[1]:getHandcardNum() > player:getHandcardNum() then
      player:drawCards(1, duanliang.name)
    end
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
})

duanliang:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return card and table.contains(card.skillNames, duanliang.name)
  end,
})

return duanliang
