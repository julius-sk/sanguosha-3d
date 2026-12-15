
local xingzhen = fk.CreateSkill{
  name = "ofl__xingzhen",
}

Fk:loadTranslationTable{
  ["ofl__xingzhen"] = "星阵",
  [":ofl__xingzhen"] = "牌堆顶的七张牌始终对你可见。你的回合外/回合内，你可以如手牌般使用或打出其中的基本牌/锦囊牌。",

  ["@[ofl__xingzhen]"] = "星阵",

  ["$ofl__xingzhen1"] = "叹世间百代如烟，望苍天九曜亘明。",
  ["$ofl__xingzhen2"] = "千万人舍生照夜，四百载星火不息！",
}

Fk:addQmlMark{
  name = xingzhen.name,
  how_to_show = function(name, value, p)
    if Self:isBuddy(p) and p:hasSkill(xingzhen.name) then
      return " "
    end
    return "#hidden"
  end,
  qml = function(name, value, p)
    if Self:isBuddy(p) and p:hasSkill(xingzhen.name) then
      local drawPile = Fk:currentRoom().draw_pile
      local cards = {}
      for i = 1, math.min(7, #drawPile), 1 do
        table.insert(cards, drawPile[i])
      end
      return {
        uri = "LunarLtk.Pages.InfoPopups",
        name = "ViewPile",
        prop = {
          ids = cards
        },
      }
    end
    return {}
  end,
}

xingzhen:addEffect("filter", {
  handly_cards = function (self, player)
    if player:hasSkill(xingzhen.name) then
      local cards = {}
      for i = 1, 7 do
        if #Fk:currentRoom().draw_pile < i then
          break
        else
          local id = Fk:currentRoom().draw_pile[i]
          if Fk:currentRoom():getCurrent() ~= player then
            if Fk:getCardById(id).type == Card.TypeBasic then
              table.insert(cards, id)
            end
          else
            if Fk:getCardById(id).type == Card.TypeTrick then
              table.insert(cards, id)
            end
          end
        end
      end
      return cards
    end
  end,
})

xingzhen:addAcquireEffect(function (self, player)
  player.room:setPlayerMark(player, "@[ofl__xingzhen]", 1)
end)

xingzhen:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@[ofl__xingzhen]", 0)
end)

return xingzhen
