-- General: tj261__sunlingluan (孙翎鸾)  Skill: 聆乐
-- original

local lingle = fk.CreateSkill {
  name = "tj261__lingle",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj261__lingle"] = "聆乐",
  [":tj261__lingle"] = "锁定技，一名角色在本轮首次造成伤害后，你摸1张牌。若此时是该角色回合外，改为摸X张牌（X为本回合全场造成的伤害值，最大为游戏玩家数）。",
}

lingle:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target and player:hasSkill(lingle.name) then
      -- first damage dealt by this character in the current round
      local damage_events = player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == target
      end, Player.HistoryRound)
      return #damage_events == 1 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 1
    if room.current ~= target then
      -- X = total damage dealt by everyone this turn, capped by the number of players
      local x = 0
      room.logic:getActualDamageEvents(999, function(e)
        x = x + e.data.damage
        return false
      end, Player.HistoryTurn)
      if x == 0 then x = data.damage end
      n = math.min(x, #room.players)
    end
    if n > 0 then
      player:drawCards(n, lingle.name)
    end
  end,
})

return lingle
