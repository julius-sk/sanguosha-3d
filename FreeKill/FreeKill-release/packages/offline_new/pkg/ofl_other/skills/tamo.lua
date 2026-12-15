
local tamo = fk.CreateSkill {
  name = "ofl__tamo",
}

Fk:loadTranslationTable{
  ["ofl__tamo"] = "榻谟",
  [":ofl__tamo"] = "游戏开始时，你可以重新分配除主公以外每名角色的座次。",

  ["$ofl__tamo1"] = "战乱不绝，天下思定，此将军之机也。",
  ["$ofl__tamo2"] = "竟长江所极，恃天堑之利，天下易图也。",
}

tamo:addEffect(fk.GameStart, {
  priority = 2,
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tamo.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player,{
      skill_name = tamo.name,
      prompt = "#tamo-invoke"
    }) then
      local availablePlayerIds = table.map(table.filter(room.players, function(p)
        return p.rest > 0 or not p.dead
      end), Util.IdMapper)
      local disabledPlayerIds = table.filter(availablePlayerIds, function(pid)
        local p = room:getPlayerById(pid)
        return p.role_shown and p.role == "lord" and not room:isGameMode("1v2_mode")
      end)
      local result = room:askToCustomDialog(player, {
        skill_name = tamo.name,
        component = {
          url = "packages/mobile/qml/TaMoBox.qml",
          prop = {
            allPlayerIds = availablePlayerIds,
            disabledPlayerIds = disabledPlayerIds,
            titleName = "$TaMo",
          },
        }
      })
      if result ~= "" then
        event:setCostData(self, { extra_data = result })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local players = table.simpleClone(room.players)
    for seat, playerId in pairs(event:getCostData(self).extra_data) do
      players[seat] = room:getPlayerById(playerId)
    end
    room.players = players
    local player_circle = {}
    for i = 1, #room.players do
      room.players[i].seat = i
      table.insert(player_circle, room.players[i].id)
    end
    for i = 1, #room.players - 1 do
      room.players[i].next = room.players[i + 1]
    end
    room.players[#room.players].next = room.players[1]
    room:setCurrent(room.players[1])
    room:doBroadcastNotify("ArrangeSeats", player_circle)
  end,
})

return tamo
