
local paoxiao = fk.CreateSkill{
  name = "wzzz__paoxiao",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) > 0 then
      return "wzzz__paoxiao_inner"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__paoxiao"] = "咆哮",
  [":wzzz__paoxiao"] = "锁定技，你使用【杀】无次数限制；你使用的【杀】被抵消时，你本回合下一次因【杀】造成的伤害+1。",

  [":wzzz__paoxiao_inner"] = "锁定技，你使用【杀】无次数限制；你使用的【杀】被抵消时，你本回合下一次因【杀】造成的伤害+1。"..
  "你每回合使用第二张【杀】时，摸一张牌。",

  ["@wzzz__paoxiao-turn"] = "咆哮",

  ["$wzzz__paoxiao1"] = "虎牢硝烟起，长坂水逆流。",
  ["$wzzz__paoxiao2"] = "万钧勇力，斩将拔旗！",
}

paoxiao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return player:hasSkill(paoxiao.name) and card and card.trueName == "slash"
  end,
})

paoxiao:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(paoxiao.name) and
      data.card.trueName == "slash" and player:getMark(paoxiao.name) > 0 then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 2, function (e)
        local use = e.data
        return use.card.trueName == "slash" and use.from == player
      end, Player.HistoryTurn)
      return #use_events == 2 and use_events[2].data == data
    end
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, paoxiao.name)
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(paoxiao.name) and
      data.card.trueName == "slash" and player:usedCardTimes("slash") > 1
  end,
  on_refresh = function(self, event, target, player, data)
    player:broadcastSkillInvoke(paoxiao.name)
    player.room:notifySkillInvoked(player, paoxiao.name, "offensive")
  end,
})

paoxiao:addEffect(fk.CardEffectCancelledOut, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player == target and data.card.trueName == "slash" and player:hasSkill(paoxiao.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@wzzz__paoxiao-turn")
  end,
})

paoxiao:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card and data.card.trueName == "slash" and
      player:getMark("@wzzz__paoxiao-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@wzzz__paoxiao-turn"))
    player.room:setPlayerMark(player, "@wzzz__paoxiao-turn", 0)
  end,
})

return paoxiao
