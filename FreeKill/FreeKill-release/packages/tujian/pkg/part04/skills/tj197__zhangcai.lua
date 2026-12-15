-- General: 武陆逊 (tj197__wuluxun)
-- Skill: 彰才 (tj197__zhangcai)
-- adapted from tenyear/pkg/tenyear_sp/skills/zhangcai.lua

local zhangcai = fk.CreateSkill{
  name = "tj197__zhangcai",
}

Fk:loadTranslationTable{
  ["tj197__zhangcai"] = "彰才",
  [":tj197__zhangcai"] = "你使用或打出有点数的牌时，你可以展示任意张与此牌点数相同的牌，然后摸X张牌并可以横置X名角色（X为展示牌中的类别数）。每回合限20次。",

  ["#tj197__zhangcai-show"] = "彰才：你可以展示任意张点数为%arg的牌，摸X张牌并可以横置X名角色（X为展示牌的类别数）",
  ["#tj197__zhangcai-show-any"] = "彰才：你可以展示任意张牌，摸X张牌并可以横置X名角色（X为展示牌的类别数）",
  ["#tj197__zhangcai-chain"] = "彰才：你可以横置至多%arg名角色",
}

-- 用户裁定 2026-12-14：每回合限20次（防止配合“儒贤”无限摸牌把牌堆摸空）
local MAX_PER_TURN = 20

local spec = {
  anim_type = "drawcard",
  times = function(self, player)
    return MAX_PER_TURN - player:usedSkillTimes(zhangcai.name, Player.HistoryTurn)
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhangcai.name) and data.card.number > 0 and
      not player:isNude() and player:usedSkillTimes(zhangcai.name, Player.HistoryTurn) < MAX_PER_TURN
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local any = player:getMark("@@tj197__ruxian") > 0
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = zhangcai.name,
      pattern = any and "." or ".|"..data.card.number,
      prompt = any and "#tj197__zhangcai-show-any" or "#tj197__zhangcai-show:::"..data.card.number,
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    local types = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(types, Fk:getCardById(id).type)
    end
    player:showCards(cards)
    local x = #types
    if player.dead or x == 0 then return end
    player:drawCards(x, zhangcai.name)
    if player.dead then return end
    local targets = table.filter(room.alive_players, function(p)
      return not p.chained
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = x,
      targets = targets,
      skill_name = zhangcai.name,
      prompt = "#tj197__zhangcai-chain:::"..x,
      cancelable = true,
    })
    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      if not p.dead and not p.chained then
        p:setChainState(true)
      end
    end
  end,
}

zhangcai:addEffect(fk.CardUsing, spec)
zhangcai:addEffect(fk.CardResponding, spec)

-- AI：展示不花代价，每种类别各展示一张（摸牌数最大、暴露最少）；横置只横置敌人
zhangcai:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local picked, types = {}, {}
    for _, id in ipairs(ai:getEnabledCards()) do
      local t = Fk:getCardById(id).type
      if not types[t] then types[t] = true table.insert(picked, id) end
    end
    return picked, #picked
  end,
})
zhangcai:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    return table.slice(tos, 1, (ai.data[4].num or 1) + 1), 1
  end,
})

return zhangcai
