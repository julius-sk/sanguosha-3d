
local longhun = fk.CreateSkill {
  name = "ty_m__longhun",
}

Fk:loadTranslationTable{
  ["ty_m__longhun"] = "龙魂",
  [":ty_m__longhun"] = "你可以将至多两张同花色的牌按以下规则使用或打出：<font color='red'>♥</font>当【桃】，"..
  "<font color='red'>♦</font>当火【杀】，♣当【闪】，♠当【无懈可击】。"..
  "若你以此法使用或打出了两张：红色牌，此牌回复值或伤害值+1；黑色牌，你获得当前回合角色一张牌。",

  ["#ty_m__longhun"] = "龙魂：将至多两张相同花色的牌当对应的牌使用或打出",

  ["$ty_m__longhun1"] = "龙战于野，其血玄黄。",
  ["$ty_m__longhun2"] = "潜龙勿用，藏锋守拙。",
}

longhun:addEffect("viewas", {
  pattern = "peach,slash,jink,nullification",
  prompt = "#longhun",
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 2,
      min_num = 1,
      pattern = ".",
    }
    if card_name == "peach" then
      vs_pattern.pattern = ".|.|heart"
    elseif card_name == "fire__slash" or card_name == "slash" then
      vs_pattern.pattern = ".|.|diamond"
    elseif card_name == "jink" then
      vs_pattern.pattern = ".|.|club"
    elseif card_name == "nullification" then
      vs_pattern.pattern = ".|.|spade"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards == 0 or #cards > 2 then return end
    local suit = Fk:getCardById(cards[1]).suit
    local c
    if suit == Card.Heart then
      c = Fk:cloneCard("peach")
    elseif suit == Card.Diamond then
      c = Fk:cloneCard("fire__slash")
    elseif suit == Card.Club then
      c = Fk:cloneCard("jink")
    elseif suit == Card.Spade then
      c = Fk:cloneCard("nullification")
    else
      return nil
    end
    c.skillName = longhun.name
    c:addSubcards(cards)
    return c
  end,
  before_use = function(self, player, use)
    local num = #use.card.subcards
    if num == 2 then
      local suit = Fk:getCardById(use.card.subcards[1]).suit
      if suit == Card.Diamond then
        use.additionalDamage = (use.additionalDamage or 0) + 1
      elseif suit == Card.Heart then
        use.additionalRecover = (use.additionalRecover or 0) + 1
      end
    end
  end,
  after_use = function (self, player, use)
    local room = player.room
    if #use.card.subcards == 2 and Fk:getCardById(use.card.subcards[1]).color == Card.Black and
      not player.dead and not room.current.dead and not room.current:isNude() then
      room:doIndicate(player, { room.current })
      local card = room:askToChooseCard(player, {
        target = room.current,
        flag = "he",
        skill_name = longhun.name,
      })
      if not table.contains(player:getCardIds("h"), card) then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, longhun.name, nil, false, player)
      end
    end
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 or
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id).suit == Card.Spade
      end) ~= nil
  end,
})

return longhun
