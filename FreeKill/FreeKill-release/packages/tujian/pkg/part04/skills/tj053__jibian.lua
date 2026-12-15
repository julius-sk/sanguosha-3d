-- General: 蒋干 (tj053__jianggan) / Skill: 急辩
-- 原创实现。判断：在拼点牌亮出时询问（延时拼点在公开结果时才询问）；点数最低为 1。
local jibian = fk.CreateSkill {
  name = "tj053__jibian",
}

Fk:loadTranslationTable{
  ["tj053__jibian"] = "急辩",
  [":tj053__jibian"] = "你拼点时，可以摸至多三张牌。若如此做，你本次拼点的牌点数-X。(X为本次摸牌数)",

  ["#tj053__jibian-choice"] = "急辩：你可以摸至多三张牌，你的拼点牌点数减少等量",
}

jibian:addEffect(fk.PindianCardsDisplayed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jibian.name) and (data.from == player or data.results[player] ~= nil)
  end,
  on_cost = function(self, event, target, player, data)
    local choice = player.room:askToChoice(player, {
      choices = { "1", "2", "3", "Cancel" },
      skill_name = jibian.name,
      prompt = "#tj053__jibian-choice",
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { n = tonumber(choice) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).n
    player:drawCards(n, jibian.name)
    local cur = data.from == player and data.fromCard.number or (data.results[player].toCard and data.results[player].toCard.number) or 1
    local delta = math.max(1, cur - n) - cur
    if delta ~= 0 then
      room:changePindianNumber(data, player, delta, jibian.name)
    end
  end,
})

-- AI：已经输了就摸满 3 张；赢着就在保持领先的前提下尽量多摸
jibian:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Pindian, true)
    if not e then return { "1" }, 1 end
    local data, me = e.data, ai.player
    local mine, other
    if data.from == me then
      mine = data.fromCard and data.fromCard.number
      for _, r in pairs(data.results) do
        if r.toCard then other = math.max(other or 0, r.toCard.number) end
      end
    else
      local r = data.results[me]
      mine = r and r.toCard and r.toCard.number
      other = data.fromCard and data.fromCard.number
    end
    if not mine or not other then return { "1" }, 1 end
    if mine <= other then return { "3" }, 1 end
    local n = math.min(3, mine - other - 1)
    if n <= 0 then return { "Cancel" }, 0 end
    return { tostring(n) }, 1
  end,
})

return jibian
