-- General: 谋曹洪 (tj021__moucaohong)
-- Skill: 探宝 (tj021__tanbao)
-- 探宝本体为 original；“摸金”的 15 个任务改编自 OL 乐曹洪〖摸金〗
-- (packages/ol/pkg/ol_other/skills/mojin.lua, GPL-3.0)。
-- 与官方的区别：奖励按网站 cards.json「摸金规则」（随机展示牌堆一张牌，观看牌堆顶其点数一半（向上取整）张牌，
-- 获得其中一张，其余弃置），不用山河图奖励牌；摸金只由探宝发起，完成后不自动开始新的摸金，
-- 而是进行探宝剩下的摸金，全部完成后重置探宝。

local tanbao = fk.CreateSkill{
  name = "tj021__tanbao",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj021__tanbao"] = "探宝",
  [":tj021__tanbao"] = "限定技，你对攻击范围内的其他角色依次执行以下操作：你获得其一张牌并进行一次“摸金”。这些“摸金”均完成后你重置此技能。",

  ["#tj021__tanbao"] = "探宝：依次获得攻击范围内每名其他角色的一张牌，并各进行一次“摸金”",
  ["@tj021__tanbao"] = "摸金",
  ["@tj021__tanbao_pending"] = "摸金剩余",
  ["#tj021__tanbao-task"] = "摸金：从三个任务中选择一个，完成后获得奖励",
  ["#tj021__tanbao-reward"] = "摸金：获得其中一张牌，其余的牌置入弃牌堆",
  ["tj021__tanbao_task1"] = "使用三张非基本牌",
  ["tj021__tanbao_task2"] = "一回合弃置两张牌",
  ["tj021__tanbao_task3"] = "使用两张装备牌",
  ["tj021__tanbao_task4"] = "使用三张基本牌",
  ["tj021__tanbao_task5"] = "使用两张锦囊牌",
  ["tj021__tanbao_task6"] = "造成至少2点伤害",
  ["tj021__tanbao_task7"] = "令角色进入濒死状态",
  ["tj021__tanbao_task8"] = "造成属性伤害",
  ["tj021__tanbao_task9"] = "获得角色一张牌",
  ["tj021__tanbao_task10"] = "使用酒杀",
  ["tj021__tanbao_task11"] = "连续使用牌指定一名目标",
  ["tj021__tanbao_task12"] = "一回合获得四张牌",
  ["tj021__tanbao_task13"] = "装备变为全场最多",
  ["tj021__tanbao_task14"] = "使用延时锦囊牌",
  ["tj021__tanbao_task15"] = "其他角色失去所有手牌",
}

local quest_mark, pending_mark = "@tj021__tanbao", "@tj021__tanbao_pending"
local count_mark, turn_mark, tos_mark = "tj021__tanbao_count", "tj021__tanbao_count-turn", "tj021__tanbao_tos"

local function task(player)
  local q = player:getMark(quest_mark)
  if q == 0 then return 0 end
  return tonumber(q:sub(#"tj021__tanbao_task" + 1))
end

local function resetCounters(player)
  local room = player.room
  room:setPlayerMark(player, count_mark, 0)
  room:setPlayerMark(player, turn_mark, 0)
  room:setPlayerMark(player, tos_mark, 0)
end

---@param player ServerPlayer
local function startQuest(player)
  local room = player.room
  local choices = {}
  for i = 1, 15 do
    table.insert(choices, "tj021__tanbao_task"..i)
  end
  local choice = room:askToChoice(player, {
    choices = room:tableRandomPick(choices, 3),
    skill_name = tanbao.name,
    prompt = "#tj021__tanbao-task",
  })
  resetCounters(player)
  room:setPlayerMark(player, quest_mark, choice)
end

--- 所有摸金完成（或没有摸金要做）时重置探宝
local function nextQuest(player)
  if player.dead then return end
  if player:getMark(pending_mark) > 0 then
    startQuest(player)
  else
    player:setSkillUseHistory(tanbao.name, 0, Player.HistoryGame)
  end
end

---@param player ServerPlayer
local function finishQuest(player)
  local room = player.room
  -- 先清掉任务，免得领奖时的移动又触发本任务
  room:setPlayerMark(player, quest_mark, 0)
  resetCounters(player)
  room:removePlayerMark(player, pending_mark, 1)
  room:notifySkillInvoked(player, tanbao.name, "drawcard")
  -- 奖励照网站 cards.json 的「摸金规则」：随机展示牌堆中一张牌，按其点数观看牌堆顶半数（向上取整）张牌，
  -- 获得其中一张，弃置其余的牌。
  if #room.draw_pile > 0 then
    local shown = table.random(room.draw_pile)
    room:showCards({ shown })
    local n = math.max(1, (Fk:getCardById(shown).number + 1) // 2)
    local top = room:getNCards(n)
    room:turnOverCardsFromDrawPile(player, top, tanbao.name)
    local got = room:askToChooseCard(player, {
      target = player,
      flag = { card_data = { { "Top", top } } },
      skill_name = tanbao.name,
      prompt = "#tj021__tanbao-reward",
    })
    if not table.contains(top, got) then got = top[1] end
    room:obtainCard(player, got, true, fk.ReasonJustMove, player, tanbao.name)
    room:cleanProcessingArea(top, tanbao.name)
  end
  nextQuest(player)
end

tanbao:addEffect("active", {
  anim_type = "big",
  prompt = "#tj021__tanbao",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(tanbao.name, Player.HistoryGame) == 0 and
      player:getMark(pending_mark) == 0 and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= player and player:inMyAttackRange(p)
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.filter(room:getOtherPlayers(player), function(p)
      return player:inMyAttackRange(p)
    end)
    room:doIndicate(player.id, table.map(targets, Util.IdMapper))
    for _, p in ipairs(targets) do
      if player.dead then return end
      if not p.dead then
        if not p:isNude() then
          local id = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = tanbao.name,
          })
          room:obtainCard(player, id, false, fk.ReasonPrey, player, tanbao.name)
        end
        if not player.dead then
          room:addPlayerMark(player, pending_mark, 1)
        end
      end
    end
    nextQuest(player)
  end,
})

--- 计数型任务：加 n，达到 need 返回 true
local function progress(player, mark, n, need)
  player.room:addPlayerMark(player, mark, n)
  return player:getMark(mark) >= need
end

tanbao:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target ~= player then return end
    local q = task(player)
    if q == 1 then
      return data.card.type ~= Card.TypeBasic
    elseif q == 3 then
      return data.card.type == Card.TypeEquip
    elseif q == 4 then
      return data.card.type == Card.TypeBasic
    elseif q == 5 then
      return data.card.type == Card.TypeTrick
    elseif q == 10 then
      return data.card.trueName == "slash" and (data.extra_data or {}).drankBuff
    elseif q == 11 then
      return true
    elseif q == 14 then
      return data.card.sub_type == Card.SubtypeDelayedTrick
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local q = task(player)
    if q == 1 or q == 4 then
      if not progress(player, count_mark, 1, 3) then return end
    elseif q == 3 or q == 5 then
      if not progress(player, count_mark, 1, 2) then return end
    elseif q == 11 then
      -- 连续两次使用牌指定了同一名角色
      local tos = table.map(data.tos or {}, Util.IdMapper)
      local last = player:getMark(tos_mark)
      if #tos == 0 then
        room:setPlayerMark(player, tos_mark, 0)
        return
      elseif last == 0 or not table.hasIntersection(tos, last) then
        room:setPlayerMark(player, tos_mark, tos)
        return
      end
    end
    finishQuest(player)
  end,
})

tanbao:addEffect(fk.Damage, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target ~= player then return end
    local q = task(player)
    return q == 6 or (q == 8 and data.damageType ~= fk.NormalDamage)
  end,
  on_use = function(self, event, target, player, data)
    if task(player) == 6 and not progress(player, count_mark, data.damage, 2) then return end
    finishQuest(player)
  end,
})

tanbao:addEffect(fk.EnterDying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return task(player) == 7 and data.damage and data.damage.from == player
  end,
  on_use = function(self, event, target, player, data)
    finishQuest(player)
  end,
})

tanbao:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    local q = task(player)
    if q == 0 then return end
    for _, move in ipairs(data) do
      if q == 2 and move.from == player and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            return true
          end
        end
      end
      if q == 15 and move.from and move.from ~= player and move.from:isKongcheng() then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            return true
          end
        end
      end
      if move.to == player then
        if q == 9 and move.from and move.from ~= player and move.moveReason == fk.ReasonPrey then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        elseif q == 12 and move.toArea == Card.PlayerHand then
          return true
        elseif q == 13 and move.toArea == Card.PlayerEquip then
          return table.every(player.room.alive_players, function(p)
            return #p:getCardIds("e") <= #player:getCardIds("e")
          end)
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local q = task(player)
    if q == 2 then
      local n = 0
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              n = n + 1
            end
          end
        end
      end
      if not progress(player, turn_mark, n, 2) then return end
    elseif q == 12 then
      local n = 0
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          n = n + #move.moveInfo
        end
      end
      if not progress(player, turn_mark, n, 4) then return end
    end
    finishQuest(player)
  end,
})

tanbao:addLoseEffect(function(self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, quest_mark, 0)
  room:setPlayerMark(player, pending_mark, 0)
  resetCounters(player)
end)

-- AI：攻击范围内敌人不少于队友且至少一名敌人时发动；摸金任务挑容易完成的
local tanbao_order = { 9, 12, 4, 11, 2, 6, 8, 1, 5, 3, 10, 13, 14, 7, 15 }
tanbao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local e, f = 0, 0
    for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
      if ai.player:inMyAttackRange(p) and not p:isNude() then
        if ai:isEnemy(p) then e = e + 1 else f = f + 1 end
      end
    end
    if e > 0 and e >= f then return { {}, {} }, 50 * (e - f) + 10 end
  end,
})
tanbao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, i in ipairs(tanbao_order) do
      if table.contains(choices, "tj021__tanbao_task" .. i) then return { "tj021__tanbao_task" .. i }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return tanbao
