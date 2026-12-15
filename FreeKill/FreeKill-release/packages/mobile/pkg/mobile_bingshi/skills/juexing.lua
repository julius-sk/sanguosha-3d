
local juexing = fk.CreateSkill {
  name = "m_shi__juexing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["m_shi__juexing"] = "绝行",
  [":m_shi__juexing"] = "锁定技，你的回合内：你使用手牌中的伤害牌额外指定所有本回合未受到过伤害的角色；"..
  "本回合未受到过伤害的其他角色的非基本手牌只能当【杀】使用或打出。",

  ["@@m_shi__juexing-turn"] = "绝行 未受伤害",

  ["$m_shi__juexing1"] = "",
  ["$m_shi__juexing2"] = "",
}

juexing:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(juexing.name) and
      table.find(player.room:getAlivePlayers(false), function (p)
        return not p:isWounded()
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers(false)) do
      if not p:isWounded() then
        room:doIndicate(player, { p })
        room:setPlayerMark(p, "@@m_shi__juexing-turn", 1)
      end
    end
  end,
})

juexing:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juexing.name) and
      player.room:getCurrent() == player and
      data.card.is_damage_card and data:isUsingHandcard() and
      table.find(data:getExtraTargets({ bypass_distances = true, bypass_times = true }), function (p)
        return p:getMark("@@m_shi__juexing-turn") > 0
      end)
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(data:getExtraTargets({ bypass_distances = true, bypass_times = true })) do
      if p:getMark("@@m_shi__juexing-turn") > 0 then
        data:addTarget(p)
      end
    end
  end,
})

juexing:addEffect(fk.Damaged, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(juexing.name, true) and
      player.room:getCurrent() == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(data.to, "@@m_shi__juexing-turn", 0)
  end,
})

juexing:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player)
    return Fk:currentRoom():getCurrent() ~= player and player:getMark("@@m_shi__juexing-turn") > 0 and
      card.type ~= Card.TypeBasic and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number)
  end,
})

--[[
juexing:addAcquireEffect(function (self, player, is_start)
  local room = player.room
  if room:getCurrent() == player then
    room.logic:getActualDamageEvents(1, function (e)
      room:addTableMarkIfNeed(player, "m_shi__juexing-turn", e.data.to)
    end, nil, Player.HistoryTurn)
  end
end)]]

return juexing
