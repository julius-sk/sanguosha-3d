-- General: tj227__cenhun (岑昏)  Skill: 暴食
-- adapted from tenyear/pkg/tenyear_other/skills/baoshi.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：准备阶段发动（可选）；「牌名带有食物的牌」不计字数（官方只有桃和酒）；
-- 发动过则回合结束时可以横置至多X名未横置的其他角色（X为亮出的食物牌数）。
--
-- 「牌名带有食物」的判定（本武将三个技能共用，改这里一处即可）：牌名里含下列任一字。
-- 用户裁定（2026-12-12）：牲畜也算食物。
-- 现有牌堆里符合的有：桃、酒、桃园结义、五谷丰登、兵粮寸断、联军盛宴、顺手牵羊、木牛流马、赤兔。

local baoshi = fk.CreateSkill {
  name = "tj227__baoshi",
}

local FOOD_CHARS = { "桃", "酒", "谷", "粮", "宴", "梅", "肉", "果", "饼", "饭", "米", "茶",
  "羊", "牛", "马", "兔", "猪", "鸡", "鸭", "鹅", "鱼" }

--- 牌名带有食物
---@param name string @ 牌名（英文内部名）
local function isFoodName(name)
  local zh = Fk:translate(name, "zh_CN")
  for _, ch in ipairs(FOOD_CHARS) do
    if zh:find(ch, 1, true) then return true end
  end
  return false
end

Fk:loadTranslationTable{
  ["tj227__baoshi"] = "暴食",
  [":tj227__baoshi"] = "准备阶段，你可以亮出牌堆顶的两张牌。若亮出牌的牌名字数之和不大于10（牌名带有食物的牌不计入牌名字数统计），你可以选择一项：1.获得所有亮出的牌；2.再亮出一张并重复此流程。若如此做，回合结束时，你可以横置X名未横置的其他角色。（X为你亮出牌中牌名带有食物的牌的数量）",

  ["#tj227__baoshi-invoke"] = "暴食：是否亮出牌堆顶的两张牌？",
  ["#tj227__baoshi-choice"] = "暴食：当前牌名字数之和为%arg，请选择一项",
  ["tj227__baoshi_prey"] = "获得所有亮出的牌",
  ["tj227__baoshi_show"] = "再亮出一张",
  ["#tj227__baoshi-chain"] = "暴食：你可以横置至多%arg名未横置的其他角色",
  ["@tj227__baoshi-turn"] = "暴食",
}

baoshi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baoshi.name) and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = baoshi.name,
      prompt = "#tj227__baoshi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getNCards(2)
    room:turnOverCardsFromDrawPile(player, cards, baoshi.name)
    local n, food = 0, 0
    local function count(id)
      local name = Fk:getCardById(id).trueName
      if isFoodName(name) then
        food = food + 1
      else
        n = n + Fk:translate(name, "zh_CN"):len()
      end
    end
    for _, id in ipairs(cards) do count(id) end
    while n <= 10 do
      local choice = room:askToChoice(player, {
        choices = { "tj227__baoshi_prey", "tj227__baoshi_show", "Cancel" },
        skill_name = baoshi.name,
        prompt = "#tj227__baoshi-choice:::" .. n,
      })
      if choice == "tj227__baoshi_prey" then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, baoshi.name, nil, true, player)
        break
      elseif choice == "tj227__baoshi_show" then
        local id = room:getNCards(1)[1]
        table.insert(cards, id)
        room:turnOverCardsFromDrawPile(player, { id }, baoshi.name)
        count(id)
        room:delay(600)
      else
        break
      end
    end
    room:cleanProcessingArea(cards, baoshi.name)
    if food > 0 and not player.dead then
      room:setPlayerMark(player, "@tj227__baoshi-turn", food)
    end
  end,
})

baoshi:addEffect(fk.TurnEnd, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and player:getMark("@tj227__baoshi-turn") > 0 and
      table.find(player.room:getOtherPlayers(player, false), function(p) return not p.chained end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@tj227__baoshi-turn")
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p) return not p.chained end),
      min_num = 1,
      max_num = n,
      prompt = "#tj227__baoshi-chain:::" .. n,
      skill_name = baoshi.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead and not p.chained then
        p:setChainState(true)
      end
    end
  end,
})

-- AI：准备阶段总是亮牌。字数和 ≤6 时再亮一张（最长的牌名 4~5 字，基本不会爆），否则收下；
--     已亮 7 张以上也收下。回合结束时横置的只选敌人。
baoshi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
baoshi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local n = tonumber((ai.data[6] or ""):split(":")[4]) or 10  -- "#tj227__baoshi-choice:::<n>"
    if n <= 6 and #ai.room.processing_area < 7 and table.contains(choices, "tj227__baoshi_show") then
      return { "tj227__baoshi_show" }, 1
    end
    return { "tj227__baoshi_prey" }, 1
  end,
})
baoshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local max = ai.data[4].num or 1
    local ret = {}
    for _, p in ipairs(ai:getEnabledTargets()) do
      if #ret >= max then break end
      if ai:isEnemy(p) then table.insert(ret, p) end
    end
    return ret, #ret
  end,
})

return baoshi
