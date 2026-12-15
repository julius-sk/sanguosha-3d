
local wanshi = fk.CreateSkill{
  name = "wanshi",
  tags = { Skill.Permanent },
}

Fk:loadTranslationTable{
  ["wanshi"] = "万世",
  [":wanshi"] = "持恒技，游戏开始前，你改为主公身份、一号位，所有角色亮出身份牌；"..
  "每轮开始时，将存活角色数调整为8，新加入的角色选择武将牌、摸起始手牌，身份为反贼；你对反贼使用牌无距离次数限制。",
}

wanshi:addEffect(fk.GamePrepared, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(wanshi.name) and player.role
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.role ~= "lord" then
      room:handleAddLoseSkills(player, "liuhe", nil, false, true)
      local lord = room:getLord()
      if lord then
        room:changeRole(lord, player.role)
      end
      room:changeRole(player, "lord")
    end
    room:moveSeatTo(player, 1, true)
    for _, p in ipairs(room:getAlivePlayers()) do
      room:setPlayerProperty(p, "role_shown", true)
    end
    room:setCurrent(player)
  end,
})

wanshi:addEffect(fk.RoundStart, {
  priority = 1.1,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(wanshi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.players) do
      if p.dead then
        room:revivePlayer(p, false, wanshi.name)
      end
    end
    if #room.players < 8 then
      for _ = 1, 8 - #room.players do
        local npc = room:addNpc(player.next, {
          role = "rebel",
          general = room:tableRandomPick(room.general_pile),
        })
        room:setPlayerProperty(npc, "role_shown", true)
        local cards = npc:drawCards(4)
        room.logic:trigger(fk.AfterDrawInitialCards, npc, { cards = cards })
      end
    end
  end,
})

wanshi:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return player:hasSkill(wanshi.name) and card and to and to.role == "rebel"
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return player:hasSkill(wanshi.name) and card and to and to.role == "rebel"
  end,
})

return wanshi
