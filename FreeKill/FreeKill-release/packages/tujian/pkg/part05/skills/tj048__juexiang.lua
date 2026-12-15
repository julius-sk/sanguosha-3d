-- General: 谋嵇康 (tj048__moujikang) / Skill: 绝响
-- 原创实现。判断：
--   * 「展示」：从牌堆里随机选一张（类别与上一次展示的不同，第一次任意）亮出来，牌留在牌堆里；
--   * 其使用的下一张牌类别不是此类别：这张牌结算完后其结束出牌阶段；是此类别：再展示一张，继续；
--   * 效果只持续这一个出牌阶段；
--   * 死亡时「无视条件」：你选一名其他角色，若其正处于出牌阶段则立即开始，否则在其下一个出牌阶段开始时生效。
local juexiang = fk.CreateSkill {
  name = "tj048__juexiang",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj048__juexiang"] = "绝响",
  [":tj048__juexiang"] = "限定技，一名其他角色的出牌阶段开始时，其随机从牌堆中展示一张与上次展示的牌类别不同的牌，若其使用的下一张牌不是此类别则其结束出牌阶段。若其未结束出牌阶段，则其使用一张牌后则重复此流程。你死亡时，你可以无视条件发动此技能。",

  ["@tj048__juexiang-phase"] = "绝响",
  ["@@tj048__juexiang_pending"] = "绝响",
  ["#tj048__juexiang-invoke"] = "绝响：是否对 %dest 发动（限定技）？",
  ["#tj048__juexiang-death"] = "绝响：你可以选择一名其他角色发动",
  ["#tj048__juexiang_show"] = "%from 因“绝响”展示了牌堆中的 %card",
}

local TYPES = { [Card.TypeBasic] = "basic", [Card.TypeTrick] = "trick", [Card.TypeEquip] = "equip" }

local function show(room, target)
  local last = target:getMark("tj048__juexiang_last")
  local ids = table.filter(room.draw_pile, function(id)
    local t = TYPES[Fk:getCardById(id).type]
    return t ~= nil and t ~= last
  end)
  if #ids == 0 then
    room:setPlayerMark(target, "@tj048__juexiang-phase", 0)
    return
  end
  local id = table.random(ids)
  local t = TYPES[Fk:getCardById(id).type]
  room:sendLog{ type = "#tj048__juexiang_show", from = target.id, card = { id } }
  room:showCards({ id })
  room:setPlayerMark(target, "tj048__juexiang_last", t)
  room:setPlayerMark(target, "@tj048__juexiang-phase", t)
end

local function start(room, target)
  room:setPlayerMark(target, "@@tj048__juexiang_pending", 0)
  room:setPlayerMark(target, "tj048__juexiang_last", 0)
  show(room, target)
end

juexiang:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(juexiang.name) and target.phase == Player.Play and
      player:usedSkillTimes(juexiang.name, Player.HistoryGame) == 0 and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, { skill_name = juexiang.name, prompt = "#tj048__juexiang-invoke::" .. target.id }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    start(player.room, target)
  end,
})

juexiang:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juexiang.name, false, true) and
      player:usedSkillTimes(juexiang.name, Player.HistoryGame) == 0 and
      #player.room.alive_players > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = player.room.alive_players,
      min_num = 1,
      max_num = 1,
      skill_name = juexiang.name,
      prompt = "#tj048__juexiang-death",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if room.current == to and to.phase == Player.Play then
      start(room, to)
    else
      room:setPlayerMark(to, "@@tj048__juexiang_pending", 1)
    end
  end,
})

-- 死亡时发动的：在其下一个出牌阶段开始时生效（不需要嵇康还在）
juexiang:addEffect(fk.EventPhaseStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:getMark("@@tj048__juexiang_pending") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    start(player.room, player)
  end,
})

juexiang:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:getMark("@tj048__juexiang-phase") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local want = player:getMark("@tj048__juexiang-phase")
    if TYPES[data.card.type] ~= want then
      room:setPlayerMark(player, "@tj048__juexiang-phase", 0)
      if not player.dead then player:endPlayPhase() end
    else
      show(room, player)
    end
  end,
})

-- AI：限定技只对手牌较多（>=3）的敌人发动
juexiang:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to) and to:getHandcardNum() >= 3
  end,
})

-- AI：死亡时选手牌最多的敌人
juexiang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if not best then return {} end
    return { best }, 1
  end,
})

return juexiang
