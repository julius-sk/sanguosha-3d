-- General: 乐小乔 (tj202__lexiaoqiao)
-- Skill: 媦婉 (tj202__weiwan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/weiwan.lua

local weiwan = fk.CreateSkill{
  name = "tj202__weiwan",
}

Fk:loadTranslationTable{
  ["tj202__weiwan"] = "媦婉",
  [":tj202__weiwan"] = "当你受到伤害后/出牌阶段限一次，你可以弃置一张“琴”，选择伤害来源/一名其他角色，随机获得至多三张其区域内花色各不相同且与此“琴”不同花色的牌。若你获得的牌数为：1，其失去1点体力且你本回合对其使用牌额外结算一次；2，你本回合对其使用牌无距离与次数限制；3，防止本回合你对其造成的伤害。",

  ["#tj202__weiwan"] = "媦婉：弃置一张“琴”，随机获得一名其他角色区域内与之花色不同的牌各一张",
  ["#tj202__weiwan-invoke"] = "媦婉：你可以弃置一张“琴”，随机获得 %dest 区域内与之花色不同的牌各一张",
}

local m_extra, m_free, m_prevent = "tj202__weiwan_extra-turn", "tj202__weiwan_free-turn", "tj202__weiwan_prevent-turn"

---@param room Room
---@param player ServerPlayer
---@param target ServerPlayer
---@param qin integer
local function doWeiwan(room, player, target, qin)
  local suit = Fk:getCardById(qin).suit
  room:throwCard({ qin }, weiwan.name, player, player)
  if player.dead or target.dead then return end
  local cardsMap = {}
  for _, id in ipairs(target:getCardIds("hej")) do
    local suit2 = Fk:getCardById(id).suit
    if suit2 ~= Card.NoSuit and suit ~= suit2 then
      cardsMap[suit2] = cardsMap[suit2] or {}
      table.insert(cardsMap[suit2], id)
    end
  end
  local get = {}
  for _, s in ipairs({ Card.Spade, Card.Heart, Card.Club, Card.Diamond }) do
    if cardsMap[s] and #get < 3 then
      table.insert(get, room:tableRandomPick(cardsMap[s], 1)[1])
    end
  end
  if #get == 0 then return end
  room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonPrey, weiwan.name, nil, true, player)
  if target.dead or player.dead then return end
  if #get == 1 then
    room:addTableMarkIfNeed(player, m_extra, target.id)
    room:loseHp(target, 1, weiwan.name)
  elseif #get == 2 then
    room:addTableMarkIfNeed(player, m_free, target.id)
  elseif #get == 3 then
    room:addTableMarkIfNeed(player, m_prevent, target.id)
  end
end

---@param player Player
---@param id integer
local function isQin(player, id)
  return Fk:getCardById(id):getMark("tj202__qiqin") > 0 and not player:prohibitDiscard(id)
end

weiwan:addEffect("active", {
  anim_type = "control",
  prompt = "#tj202__weiwan",
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_num = 1,
  target_num = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and isQin(player, to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    doWeiwan(room, effect.from, effect.tos[1], effect.cards[1])
  end,
})

weiwan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weiwan.name) and data.from and data.from ~= player and
      not data.from.dead and
      table.find(player:getCardIds("he"), function(id)
        return isQin(player, id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local ids = table.filter(player:getCardIds("he"), function(id)
      return isQin(player, id)
    end)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = weiwan.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj202__weiwan-invoke::"..data.from.id,
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { data.from }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    doWeiwan(player.room, player, data.from, event:getCostData(self).cards[1])
  end,
})

weiwan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and
      table.find(data.tos, function(p)
        return table.contains(player:getTableMark(m_free), p.id)
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- 1 card: cards used on that player take effect one more time this turn
weiwan:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      table.find(data.tos, function(p)
        return table.contains(player:getTableMark(m_extra), p.id)
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    for _, p in ipairs(data.tos) do
      if table.contains(player:getTableMark(m_extra), p.id) then
        data:changeEffectTimes(p, 1)
      end
    end
  end,
})

weiwan:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark(m_free), to.id)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark(m_free), to.id)
  end,
})

-- 3 cards: prevent the damage dealt to that player this turn
weiwan:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark(m_prevent), data.to.id)
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

-- AI：只对敌人用。按能拿到的花色数估值：1 张（还令其失去 1 点体力）> 3 张 > 2 张
---@return number
local function weiwanValue(qin, to)
  local suit, suits, n = Fk:getCardById(qin).suit, {}, 0
  for _, id in ipairs(to:getCardIds("hej")) do
    local s = Fk:getCardById(id).suit
    if s ~= Card.NoSuit and s ~= suit and not suits[s] then
      suits[s] = true
      n = n + 1
    end
  end
  if n == 0 then return 0 end
  return ({ 260, 120, 150, 150 })[n] - 30
end

weiwan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best, best_val = nil, 0
    for _, qin in ipairs(ai:getEnabledCards()) do
      for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
        if ai:isEnemy(p) then
          local v = weiwanValue(qin, p)
          if v > best_val then best, best_val = { { qin }, { p } }, v end
        end
      end
    end
    return best, best_val
  end,
})

-- 受到伤害后：伤害来源是敌人才弃“琴”
weiwan:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local id = tonumber(ai.data[2]:split(":")[3])
    local from = id and ai.room:getPlayerById(id)
    if not (from and ai:isEnemy(from)) then return {}, 0 end
    local best, best_val = nil, 0
    for _, qin in ipairs(ai:getEnabledCards()) do
      local v = weiwanValue(qin, from)
      if v > best_val then best, best_val = qin, v end
    end
    if not best then return {}, 0 end
    return { best }, best_val
  end,
})

return weiwan
