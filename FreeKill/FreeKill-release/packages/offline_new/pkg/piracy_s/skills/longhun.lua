
local longhun = fk.CreateSkill {
  name = "ofl__longhun",
}

Fk:loadTranslationTable{
  ["ofl__longhun"] = "龙魂",
  [":ofl__longhun"] = "你可以将一张红色牌当【桃】或火【杀】、黑色牌当【无懈可击】或【闪】使用或打出；"..
  "你的〖龙魂〗转化牌造成的伤害、回复的体力+1且不能被响应。",

  ["#ofl__longhun"] = "龙魂：将红色牌当【桃】或火【杀】、黑色牌当【无懈可击】或【闪】使用或打出",
}

longhun:addEffect("viewas", {
  mute = true,
  pattern = "peach,slash,jink,nullification",
  prompt = "#ofl__longhun",
  interaction = function (self, player)
    local all_names = { "fire__slash", "jink", "peach", "nullification" }
    local names = player:getViewAsCardNames(longhun.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 1,
      min_num = 1,
      pattern = ".",
    }
    if card_name == "peach" or card_name == "fire__slash" or card_name == "slash" then
      vs_pattern.pattern = ".|.|red"
    elseif card_name == "jink" or card_name == "nullification" then
      vs_pattern.pattern = ".|.|black"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or self.interaction.data == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = longhun.name
    card:addSubcards(cards)
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    use.disresponsiveList = table.simpleClone(room.players)
    if use.card.is_damage_card then
      use.additionalDamage = (use.additionalDamage or 0) + 1
    elseif use.card.name == "peach" then
      use.additionalRecover = (use.additionalRecover or 0) + 1
    end
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 or
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id).color == Card.Black
      end) ~= nil
  end,
})

return longhun
