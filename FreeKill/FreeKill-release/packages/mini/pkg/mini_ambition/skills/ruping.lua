
local ruping = fk.CreateSkill {
  name = "ruping",
}

Fk:loadTranslationTable{
  ["ruping"] = "入枰",
  [":ruping"] = "锁定技，游戏开始时，你令自己和两名其他角色获得“入枰”标记。"..
  "拥有“入枰”标记的角色使用【杀】只能选择彼此为目标，直到其他拥有“入枰”标记的角色全部死亡或直到杀死一名角色。"..
  "拥有“入枰”标记的角色杀死彼此后，令一名角色摸两张牌并回复1点体力。",

  ["#ruping-choose"] = "入枰：令你和两名角色“入枰”，使用【杀】只能选择彼此为目标",
  ["@@ruping"] = "入枰",
  ["#ruping-draw"] = "入枰：令一名角色摸两张牌并回复1点体力",
}

ruping:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(ruping.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = {}
    if #room:getOtherPlayers(player, false) > 0 then
      tos = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 2,
        max_num = 2,
        prompt = "#ruping-choose",
        skill_name = ruping.name,
        cancelable = false,
      })
    end
    table.insert(tos, player)
    for _, p in ipairs(tos) do
      room:setPlayerMark(p, "@@ruping", 1)
      room:setPlayerMark(p, "ruping_prohibit", 1)
    end
  end,
})

ruping:addEffect(fk.Deathed, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return data.killer == player and player:getMark("@@ruping") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "ruping_prohibit", 0)
    if data.extra_data and data.extra_data.ruping then
      local to = room:askToChoosePlayers(player, {
        targets = room:getAlivePlayers(false),
        min_num = 1,
        max_num = 1,
        prompt = "#ruping-draw",
        skill_name = ruping.name,
        cancelable = false,
      })[1]
      to:drawCards(2, ruping.name)
      if not to.dead then
        room:recover{
          who = to,
          num = 1,
          recoverBy = player,
          skillName = ruping.name,
        }
      end
    end
  end,
})

ruping:addEffect(fk.BuryVictim, {
  can_refresh = function (self, event, target, player, data)
    return target:getMark("@@ruping") > 0 and data.killer == player and player:getMark("@@ruping") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.ruping = true
  end,
})

ruping:addEffect("prohibit", {
  is_prohibited = function (self, from, to, card)
    if from and from:getMark("@@ruping") > 0 and from:getMark("ruping_prohibit") > 0 and
      card and card.trueName == "slash" then
      if table.find(Fk:currentRoom().alive_players, function (p)
        return p:getMark("@@ruping") > 0 and p ~= from
      end) then
        return to:getMark("@@ruping") == 0
      end
    end
  end,
})

return ruping
