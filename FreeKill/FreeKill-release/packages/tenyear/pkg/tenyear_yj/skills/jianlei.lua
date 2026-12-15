
local jianlei = fk.CreateSkill {
  name = "jianlei",
}

Fk:loadTranslationTable{
  ["jianlei"] = "坚垒",
  [":jianlei"] = "你可以将装备区内的黑色/红色牌当【杀】/【闪】使用或打出。"..
  "你的装备栏内每有一种花色，你的攻击范围+1，若包含四种花色，其他角色计算与你的距离+1。",

  ["#jianlei"] = "坚垒：将装备区内的黑色牌当【杀】、红色牌当【闪】使用或打出",

  ["$jianlei1"] = "老虎岭上老虎塞，老虎帐下老虎崽！",
  ["$jianlei2"] = "众军听令！巨石滚木，尽数堆上岭来！",
}

jianlei:addEffect("viewas", {
  pattern = "slash,jink",
  prompt = "#jianlei",
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 1,
      min_num = 1,
      pattern = ".|.|black,red|equip",
    }
    if card_name == "slash" then
      vs_pattern.pattern = ".|.|black|equip"
    elseif card_name == "jink" then
      vs_pattern.pattern = ".|.|red|equip"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:getCardById(cards[1])
    local card
    if c.color == Card.Black then
      card = Fk:cloneCard("slash")
    elseif c.color == Card.Red then
      card = Fk:cloneCard("jink")
    else
      return nil
    end
    card.skillName = jianlei.name
    card:addSubcard(cards[1])
    return card
  end,
})

jianlei:addEffect("atkrange", {
  correct_func = function(self, from, to)
    if from:hasSkill(jianlei.name) then
      local suits = {}
      for _, id in ipairs(from:getCardIds("e")) do
        table.insertIfNeed(suits, Fk:getCardById(id).suit)
      end
      table.removeOne(suits, Card.NoSuit)
      return #suits
    end
  end,
})

jianlei:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(jianlei.name) then
      local suits = {}
      for _, id in ipairs(to:getCardIds("e")) do
        table.insertIfNeed(suits, Fk:getCardById(id).suit)
      end
      table.removeOne(suits, Card.NoSuit)
      if #suits == 4 then
        return 1
      end
    end
  end,
})

return jianlei
