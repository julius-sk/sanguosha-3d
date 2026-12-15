
local lunshi = fk.CreateSkill {
  name = "tymou__lunshi",
}

Fk:loadTranslationTable{
  ["tymou__lunshi"] = "论势",
  [":tymou__lunshi"] = "若你两种颜色手牌数相同，你可以将一张手牌当不可被响应的【无懈可击】使用。",

  ["#tymou__lunshi"] = "论势：你可以将一张手牌当【无懈可击】使用",

  ["$tymou__lunshi1"] = "曹公济天下大难，必定霸王之业。",
  ["$tymou__lunshi2"] = "智者审于良主，袁公未知用人之机。",
}

lunshi:addEffect("viewas", {
  anim_type = "control",
  pattern = "nullification",
  prompt = "#tymou__lunshi",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:cloneCard("nullification", nil, nil, lunshi.name, cards)
  end,
  before_use = function (self, player, use)
    use.disresponsiveList = table.simpleClone(player.room.players)
  end,
  enabled_at_response = function (self, player, response)
    if response or player:isKongcheng() then return end
    local red, black = 0, 0
    for _, id in ipairs(player:getCardIds("h")) do
      local color = Fk:getCardById(id).color
      if color == Card.Black then
        black = black + 1
      elseif color == Card.Red then
        red = red + 1
      end
    end
    return red == black
  end,
  enabled_at_nullification = function (self, player, data)
    return data and not player:isKongcheng()
  end,
})

return lunshi
