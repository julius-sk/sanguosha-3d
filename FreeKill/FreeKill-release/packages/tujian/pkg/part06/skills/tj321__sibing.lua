-- General: tj321__mouluzhi (谋卢植)  Skill: tj321__sibing (司兵)
-- adapted from ol/ol_mou/skills/sibing.lua
local sibing = fk.CreateSkill {
  name = "tj321__sibing",
}

Fk:loadTranslationTable{
  ["tj321__sibing"] = "司兵",
  [":tj321__sibing"] = "每回合各限一次，①当你使用伤害牌指定唯一目标时，你可以弃置任意张红色牌令目标弃置等量红色手牌，否则不能响应该牌；②以你为目标的伤害牌结算完成后，若未对你造成伤害，你可以弃置一张黑色牌并视为使用一张【杀】。",

  ["#sibing1-invoke"] = "司兵：你可以弃置任意张红色牌，令 %dest 需弃置等量红色手牌，否则其不能响应此牌",
  ["#tj321__sibing-discard"] = "司兵：你需弃置%arg张红色手牌，否则不能响应此%arg2",
  ["#sibing2-invoke"] = "司兵：你可以弃置一张黑色牌，视为使用一张【杀】",

}

sibing:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(sibing.name) and not data.cancelled and
      data.card.is_damage_card and not data.to.dead and data:isOnlyTarget(data.to) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = sibing.name,
      pattern = ".|.|heart,diamond",
      prompt = "#sibing1-invoke::"..data.to.id,
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, {tos = {data.to}, cards = cards})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = #event:getCostData(self).cards
    room:throwCard(event:getCostData(self).cards, sibing.name, player, player)
    if data.to.dead then return end
    if #room:askToDiscard(data.to, {
      min_num = n,
      max_num = n,
      include_equip = false,
      skill_name = sibing.name,
      pattern = ".|.|heart,diamond",
      prompt = "#tj321__sibing-discard:::"..n..":"..data.card:toLogString(),
      cancelable = true,
    }) == 0 then
      data:setDisresponsive(data.to)
    end
  end,
})

sibing:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(sibing.name) and table.contains(data.tos, player) and
      data.card.is_damage_card and not (data.damageDealt and data.damageDealt[player]) and
      not player:isNude() and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
      local slash = Fk:cloneCard("slash")
      slash.skillName = sibing.name
      return not not table.find(player.room.alive_players, function(p)
        return player:canUseTo(slash, p, { bypass_times = true })
      end)
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local slash = Fk:cloneCard("slash")
    slash.skillName = sibing.name
    local targets = table.filter(room.alive_players, function(p)
      return player:canUseTo(slash, p, { bypass_times = true })
    end)
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      pattern = ".|.|spade,club",
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = sibing.name,
      prompt = "#sibing2-invoke",
      cancelable = true,
      will_throw = true,
    })
    if #to > 0 and #card > 0 then
      event:setCostData(self, { tos = to, cards = card })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, sibing.name, player, player)
    local to = event:getCostData(self).tos[1]
    if not to.dead then
      room:useVirtualCard("slash", nil, player, to, sibing.name, true)
    end
  end,
})

-- AI：①对敌人弃一张最不值钱的红色牌（不弃【桃】）；被要求弃红牌时，若留得下一张【闪】且红牌够就弃，否则不弃（此牌不可响应）；
-- ②弃一张最不值钱的黑色牌对收益最高的敌人视为使用【杀】。
local function sibingCheap(ai, ids)
  ids = table.filter(ids, function(id) return Fk:getCardById(id).trueName ~= "peach" end)
  ai:sortCards(ids, "keep_value")
  return ids
end
sibing:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local prompt = ai.data[2] or ""
    local cards = sibingCheap(ai, ai:getEnabledCards())
    if prompt:startsWith("#sibing1-invoke") then
      local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or -1)
      if to and ai:isEnemy(to) and #cards > 0 then return { cards[1] }, 1 end
      return {}, 0
    end
    local n = (ai.data[4] or {}).min_num or 1
    local jink = table.find(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end)
    if not jink then return {}, 0 end
    table.removeOne(cards, jink)
    if #cards < n then return {}, 0 end
    return table.slice(cards, 1, n + 1), 1
  end,
})
local function sibingPlan(ai)
  if ai.mem.tj321__sibing ~= nil then return ai.mem.tj321__sibing end
  local res = false
  local cards = sibingCheap(ai, ai:getEnabledCards())
  if #cards > 0 then
    local slash = Fk:cloneCard("slash")
    slash.skillName = sibing.name
    local best, bv = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic) logic:useCard { from = ai.player, tos = { p }, card = slash } end)
        if v > bv then best, bv = p, v end
      end
    end
    if best then res = { best, cards[1] } end
  end
  ai.mem.tj321__sibing = res
  return res
end
sibing:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local r = sibingPlan(ai)
    if not r then return nil, 0 end
    return { r[2] }, 1
  end,
  choose_players = function(self, ai)
    local r = sibingPlan(ai)
    if not r then return nil, 0 end
    return { r[1] }, 1
  end,
})

return sibing
