local poshi = fk.CreateSkill{
  name = "ofl__poshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__poshi"] = "迫视",
  [":ofl__poshi"] = "锁定技，你和装备区里牌数大于你的角色：相互计算距离为1；不能响应对方使用的牌。",
}

poshi:addEffect("distance", {
  fixed_func = function(self, from, to)
    if from:hasSkill(poshi.name) and #to:getCardIds("e") > #from:getCardIds("e") then
      return 1
    end
    if to:hasSkill(poshi.name) and #from:getCardIds("e") > #to:getCardIds("e") then
      return 1
    end
  end,
})

poshi:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(poshi.name) and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return #p:getCardIds("e") > #player:getCardIds("e")
      end)
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(player.room:getOtherPlayers(player, false)) do
      if #p:getCardIds("e") > #player:getCardIds("e") then
        data:setDisresponsive(p)
      end
    end
  end,
})

poshi:addEffect(fk.CardUsing, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return #target:getCardIds("e") > #player:getCardIds("e") and player:hasSkill(poshi.name) and
      (data.card.trueName == "slash" and table.contains(data.tos, player) or data.card:isCommonTrick())
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive(player)
  end,
})

return poshi
