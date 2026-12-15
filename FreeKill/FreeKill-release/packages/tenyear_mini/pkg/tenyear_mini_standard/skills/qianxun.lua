
local qianxun = fk.CreateSkill{
  name = "ty_m__qianxun",
}

Fk:loadTranslationTable{
  ["ty_m__qianxun"] = "谦逊",
  [":ty_m__qianxun"] = "当其他角色使用的锦囊牌或【杀】对你生效时，若你是唯一目标，则你可以将所有手牌移出游戏直到回合结束。",

  ["$ty_m__qianxun"] = "谦逊",

  ["$ty_m__qianxun1"] = "",
  ["$ty_m__qianxun2"] = "",
}

qianxun:addEffect(fk.CardEffecting, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianxun.name) and
      data.from ~= player and (data.card.type == Card.TypeTrick or data.card.trueName == "slash") and
      data:isOnlyTarget(player) and not player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile("$ty_m__qianxun", player:getCardIds("h"), false, qianxun.name)
  end,
})

qianxun:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return #player:getPile("$ty_m__qianxun") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, player:getPile("$ty_m__qianxun"), false)
  end,
})

return qianxun
