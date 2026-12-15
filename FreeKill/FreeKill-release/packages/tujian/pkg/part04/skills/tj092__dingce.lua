-- General: tj092__jieguojia (界郭嘉)  Skill: 定策
-- 原创技能（无官方对应）。谋略值 = 标记 @tj092__moulve，上限 10，发动〖百出〗时消耗。
-- 「若你有谋略值，你视为拥有百出」：〖百出〗本来就在武将牌上，且没有谋略值时无法发动，所以这句不需要额外实现。

local dingce = fk.CreateSkill {
  name = "tj092__dingce",
}

Fk:loadTranslationTable{
  ["tj092__dingce"] = "定策",
  [":tj092__dingce"] = "每轮开始时，你获得5点谋略值（谋略值的上限为10；若你有谋略值，你视为拥有〖百出〗）。"..
  "每个回合结束时，你获得X点谋略值（X为你本回合使用/打出牌的类别数）。",

  ["@tj092__moulve"] = "谋略值",
}

local function gain(player, n)
  local room = player.room
  local now = player:getMark("@tj092__moulve")
  n = math.min(n, 10 - now)
  if n > 0 then
    room:setPlayerMark(player, "@tj092__moulve", now + n)
  end
end

dingce:addEffect(fk.RoundStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dingce.name) and player:getMark("@tj092__moulve") < 10
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    gain(player, 5)
  end,
})

--- 本回合使用/打出过的牌的类别数
local function typeCount(player)
  local types = {}
  local logic = player.room.logic
  logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
    if e.data.from == player then table.insertIfNeed(types, e.data.card.type) end
    return false
  end, Player.HistoryTurn)
  logic:getEventsOfScope(GameEvent.RespondCard, 1, function(e)
    if e.data.from == player then table.insertIfNeed(types, e.data.card.type) end
    return false
  end, Player.HistoryTurn)
  return #types
end

dingce:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dingce.name) and player:getMark("@tj092__moulve") < 10 and typeCount(player) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    gain(player, typeCount(player))
  end,
})

dingce:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@tj092__moulve", 0)
end)

return dingce
