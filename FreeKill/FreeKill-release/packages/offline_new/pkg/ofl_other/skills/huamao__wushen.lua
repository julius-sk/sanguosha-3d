local wushen = fk.CreateSkill {
  name = "huamao__wushen",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if player:getTableMark("huamao_suit")[self.name] then
      return self.name.."_inner:"..player:getTableMark("huamao_suit")[self.name]
    end
  end,
}

Fk:loadTranslationTable{
  ["huamao__wushen"] = "武神",
  [":huamao__wushen"] = "锁定技，你的<font color='red'>♥</font>手牌视为【杀】；你使用<font color='red'>♥</font>【杀】无距离限制。",

  [":huamao__wushen_inner"] = "锁定技，你的{1}手牌视为【杀】；你使用{1}【杀】无距离限制。",
}

local U = require "packages.utility.utility"

wushen:addEffect("filter", {
  card_filter = function(self, to_select, player)
    return player:hasSkill(wushen.name) and
      to_select.suit == U.ConvertSuit((player:getTableMark("huamao_suit")[wushen.name] or "log_heart"), "sym", "int") and
      table.contains(player:getCardIds("h"), to_select.id)
  end,
  view_as = function(self, player, card)
    local c = Fk:cloneCard("slash", U.ConvertSuit((player:getTableMark("huamao_suit")[wushen.name] or "log_heart"), "sym", "int"), card.number)
    c.skillName = wushen.name
    return c
  end,
})

wushen:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return player:hasSkill(wushen.name) and card and card.trueName == "slash" and
      card.suit == player:getTableMark("huamao_suit")[wushen.name] or Card.Heart
  end,
})

wushen:addLoseEffect(function (self, player, is_death)
  local mark = player:getTableMark("huamao_suit")
  mark[wushen.name] = nil
  player.room:setPlayerMark(player, "huamao_suit", mark)
end)

return wushen
