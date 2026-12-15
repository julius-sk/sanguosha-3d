
local xiayong = fk.CreateSkill {
  name = "m_shi__xiayong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["m_shi__xiayong"] = "狭勇",
  [":m_shi__xiayong"] = "锁定技，你的回合内：你对本回合未受到过伤害的角色使用牌无次数限制；"..
  "本回合受到过伤害的角色的非基本手牌只能当【杀】使用或打出。",

  ["$m_shi__xiayong1"] = "",
  ["$m_shi__xiayong2"] = "",
}

xiayong:addEffect(fk.Damaged, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(xiayong.name, true) and player.room:getCurrent() == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "m_shi__xiayong-turn", data.to)
  end,
})

xiayong:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:hasSkill(xiayong.name) and Fk:currentRoom():getCurrent() == player and card and to and
      not table.contains(player:getTableMark("m_shi__xiayong-turn"), to)
  end,
})

xiayong:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player)
    local current = Fk:currentRoom():getCurrent()
    return current and current:hasSkill(xiayong.name) and
      table.contains(current:getTableMark("m_shi__xiayong-turn"), player) and
      card.type ~= Card.TypeBasic and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number)
  end,
})

xiayong:addAcquireEffect(function (self, player, is_start)
  local room = player.room
  if room:getCurrent() == player then
    room.logic:getActualDamageEvents(1, function (e)
      room:addTableMarkIfNeed(player, "m_shi__xiayong-turn", e.data.to)
    end, nil, Player.HistoryTurn)
  end
end)

return xiayong
