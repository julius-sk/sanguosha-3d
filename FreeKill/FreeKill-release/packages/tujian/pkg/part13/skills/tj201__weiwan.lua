-- General: 谋小乔 (tj201__mouxiaoqiao) / Skill: 媦婉 (tj201__weiwan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/weiwan.lua (FreeKill community packages, GPL-3.0)
-- 与官方的区别：不弃“琴”、不排除花色；目标有四种花色时随机取其中三种（“至多三张”）。
-- 乐小乔的同名技能 tj202__weiwan（part04）带“琴”和“额外结算 / 防止伤害”，效果不同，所以单独写。
local weiwan = fk.CreateSkill{
  name = "tj201__weiwan",
}

Fk:loadTranslationTable{
  ["tj201__weiwan"] = "媦婉",
  [":tj201__weiwan"] = "出牌阶段限一次，你选择一名其他角色，随机获得至多三张其区域内花色各不相同的牌。若你获得的牌数为：1，其失去1点体力；2，你本回合对其使用牌无距离与次数限制；3，你本回合不能对其使用牌。",

  ["#tj201__weiwan"] = "媦婉：随机获得一名其他角色区域内花色各不相同的牌（至多三张）",
}

local m_free, m_ban = "tj201__weiwan_free-turn", "tj201__weiwan_ban-turn"

weiwan:addEffect("active", {
  anim_type = "control",
  prompt = "#tj201__weiwan",
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isAllNude()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local bySuit = {}
    for _, id in ipairs(target:getCardIds("hej")) do
      local s = Fk:getCardById(id).suit
      if s ~= Card.NoSuit then
        bySuit[s] = bySuit[s] or {}
        table.insert(bySuit[s], id)
      end
    end
    local suits = {}
    for s, _ in pairs(bySuit) do table.insert(suits, s) end
    suits = table.random(suits, 3)
    local get = {}
    for _, s in ipairs(suits) do
      table.insert(get, table.random(bySuit[s]))
    end
    if #get == 0 then return end
    room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonPrey, weiwan.name, nil, false, player)
    if target.dead or player.dead then return end
    if #get == 1 then
      room:loseHp(target, 1, weiwan.name)
    elseif #get == 2 then
      room:addTableMarkIfNeed(player, m_free, target.id)
    elseif #get == 3 then
      room:addTableMarkIfNeed(player, m_ban, target.id)
    end
  end,
})

weiwan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.find(data.tos, function(p)
      return table.contains(player:getTableMark(m_free), p.id)
    end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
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

weiwan:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    -- from 可能为 nil（如【闪电】转移时检查下家是否被禁止）
    return from and card and to and table.contains(from:getTableMark(m_ban), to.id)
  end,
})

-- AI：对敌人发动（三种结果都对我方有利），推演「随机拿到的牌 + 只拿到 1 张时其失去 1 点体力」，取收益最高的敌人。
weiwan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local bySuit = {}
        for _, id in ipairs(p:getCardIds("hej")) do
          local s = Fk:getCardById(id).suit
          if s ~= Card.NoSuit and not bySuit[s] then bySuit[s] = id end
        end
        local get = {}
        for _, id in pairs(bySuit) do
          if #get < 3 then table.insert(get, id) end
        end
        if #get > 0 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:obtainCard(player, get, false, fk.ReasonPrey, player, weiwan.name)
            if #get == 1 then logic:loseHp(p, 1, weiwan.name) end
          end)
          if v > best_v then best, best_v = p, v end
        end
      end
    end
    if not best then return nil end
    return { {}, { best } }, best_v
  end,
})

return weiwan
