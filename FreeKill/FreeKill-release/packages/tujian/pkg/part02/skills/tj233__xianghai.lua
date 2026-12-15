-- General: 周处 (tj233__zhouchu) / Skill: 乡害 (tj233__xianghai)
-- original (name after mobile/pkg/mobile_shiji/skills/xianghai.lua)
local xianghai = fk.CreateSkill {
  name = "tj233__xianghai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj233__xianghai"] = "乡害",
  [":tj233__xianghai"] = "锁定技，其他势力角色的手牌上限-1，你的手牌上限+X，你的拼点牌点数+X。你使用与本回合你的拼点牌相同花色的牌不能被响应。（X为你失去的体力值）",

  ["@tj233__xianghai-turn"] = "乡害",
}

xianghai:addEffect("maxcards", {
  correct_func = function(self, player)
    local n = 0
    if player:hasSkill(xianghai.name) then
      n = n + player:getLostHp()
    end
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if p ~= player and p.kingdom ~= player.kingdom and p:hasSkill(xianghai.name) then
        n = n - 1
      end
    end
    return n
  end,
})

-- pindian number +X, and record the suit of your pindian card for this turn
xianghai:addEffect(fk.PindianCardsDisplayed, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(xianghai.name) and (data.from == player or data.results[player] ~= nil)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local card = data.from == player and data.fromCard or data.results[player].toCard
    if card and card.suit ~= Card.NoSuit then
      local suits = player:getTableMark("tj233__xianghai_suits-turn")
      if table.insertIfNeed(suits, card.suit) then
        room:setPlayerMark(player, "tj233__xianghai_suits-turn", suits)
        local mark = player:getMark("@tj233__xianghai-turn")
        if mark == 0 then mark = "" end
        room:setPlayerMark(player, "@tj233__xianghai-turn", mark..Fk:translate(card:getSuitString(true)))
      end
    end
    if player:getLostHp() > 0 then
      room:changePindianNumber(data, player, player:getLostHp(), xianghai.name)
    end
  end,
})

xianghai:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xianghai.name) and
      table.contains(player:getTableMark("tj233__xianghai_suits-turn"), data.card.suit)
  end,
  on_use = function(self, event, target, player, data)
    data.disresponsiveList = table.simpleClone(player.room.players)
  end,
})

return xianghai
