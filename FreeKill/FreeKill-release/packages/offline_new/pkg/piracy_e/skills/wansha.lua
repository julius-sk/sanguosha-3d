local wansha = fk.CreateSkill {
  name = "ofl_ex2__wansha",
}

Fk:loadTranslationTable{
  ["ofl_ex2__wansha"] = "完杀",
  [":ofl_ex2__wansha"] = "你的回合内，其他角色的红色牌均视为【杀】，所有【杀】伤害+1；当你杀死一名角色时，〖乱武〗视为未发动过。",

  ["$ofl_ex2__wansha1"] = "你们的挣扎，不过是苟延残喘罢了！",
  ["$ofl_ex2__wansha2"] = "南斗掌生，北斗主死！",
}

wansha:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, card, player, isJudgeEvent)
    local current = Fk:currentRoom():getCurrent()
    return current and current ~= player and
      current:hasSkill(wansha.name) and
      card.color == Card.Red and
      (table.contains(player:getCardIds("h"), card.id) or isJudgeEvent)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number)
  end,
})

wansha:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wansha.name) and player.room:getCurrent() == player and
      data.card.trueName == "slash"
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

wansha:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wansha.name) and data.killer == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:setSkillUseHistory("luanwu", 0, Player.HistoryGame)
  end,
})

return wansha
