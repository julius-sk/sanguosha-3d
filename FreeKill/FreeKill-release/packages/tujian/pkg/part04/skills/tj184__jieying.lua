-- General: 谋甘宁 (tj184__mouganning) / Skill: 劫营
-- 原创实现。判断：
--   * X 为游戏轮数（最多其他角色数）；X ≤ 3 时每人至少一枚；X > 3 时三枚分给其中的人，有人分不到；
--   * 每轮重新分配，上一轮剩下的“劫营”清空；标记只有你看得见（存在你的私有记录里）；
--   * 「回合外」：不是其回合；额外回合在即将开始时拦截（改为你在当前回合结束后执行一个额外回合）；
--   * 获得技能没有「之前」的时机，在其获得后立即转给你（主技能才算，装备 / 附加技能不算）。
local jieying = fk.CreateSkill {
  name = "tj184__jieying",
}

Fk:loadTranslationTable{
  ["tj184__jieying"] = "劫营",
  [":tj184__jieying"] = "每轮开始时，你秘密将三枚“劫营”标记分配给X名其他角色。有此标记的角色于回合外即将摸至少两张牌/回复体力/加体力上限/执行额外的回合/获得技能时前，你弃置其一枚“劫营”标记，然后改为由你执行此操作。（X为游戏轮数）",

  ["#tj184__jieying-choose"] = "劫营：秘密选择 %arg 名其他角色分配三枚“劫营”",
  ["#tj184__jieying-extra"] = "劫营：选择一名角色，给其一枚“劫营”（还剩 %arg 枚）",
  ["#tj184__jieying_log"] = "%from 的“劫营”生效，夺走了 %to 的 %arg",
  ["tj184__jieying_draw"] = "摸牌",
  ["tj184__jieying_recover"] = "回复体力",
  ["tj184__jieying_maxhp"] = "加体力上限",
  ["tj184__jieying_turn"] = "额外回合",
  ["tj184__jieying_skill"] = "技能",
}

local function key(player) return "tj184__jieying_" .. player.id end

local function steal(player, victim, what)
  local room = player.room
  room:removePlayerMark(victim, key(player), 1)
  room:notifySkillInvoked(player, jieying.name, "control")
  room:sendLog{ type = "#tj184__jieying_log", from = player.id, to = { victim.id }, arg = what }
end

local function outside(victim)
  return victim.room.current ~= victim
end

local function owners(room, victim)
  return table.filter(room:getAlivePlayers(), function(p)
    return p ~= victim and p:hasSkill(jieying.name) and victim:getMark(key(p)) > 0
  end)
end

jieying:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieying.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.players) do room:setPlayerMark(p, key(player), 0) end
    local others = room:getOtherPlayers(player, false)
    local x = math.min(room:getBanner("RoundCount") or 1, #others)
    local tos = room:askToChoosePlayers(player, {
      targets = others,
      min_num = x,
      max_num = x,
      skill_name = jieying.name,
      prompt = "#tj184__jieying-choose:::" .. x,
      cancelable = false,
      no_indicate = true,
    })
    if #tos < x then
      tos = table.random(others, x)
    end
    -- X ≤ 3：每人至少一枚，剩下的再分；X > 3：三枚分给其中的人，有人分不到（用户 2026-12-12 裁定）
    local left = 3
    if x <= 3 then
      for _, p in ipairs(tos) do room:addPlayerMark(p, key(player), 1) end
      left = 3 - x
    end
    for i = left, 1, -1 do
      local p = room:askToChoosePlayers(player, {
        targets = tos,
        min_num = 1,
        max_num = 1,
        skill_name = jieying.name,
        prompt = "#tj184__jieying-extra:::" .. i,
        cancelable = false,
        no_indicate = true,
      })[1] or table.random(tos)
      room:addPlayerMark(p, key(player), 1)
    end
  end,
})

-- 摸至少两张牌
jieying:addEffect(fk.BeforeDrawCard, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.who == target and target ~= player and data.num >= 2 and outside(target) and
      owners(player.room, target)[1] == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = data.num
    data.num = 0
    steal(player, target, "tj184__jieying_draw")
    player:drawCards(n, jieying.name)
  end,
})

-- 回复体力
jieying:addEffect(fk.PreHpRecover, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and outside(target) and owners(player.room, target)[1] == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = data.num
    data:preventRecover()
    steal(player, target, "tj184__jieying_recover")
    if player:isWounded() then
      player.room:recover{ who = player, num = math.min(n, player.maxHp - player.hp), recoverBy = player, skillName = jieying.name }
    end
  end,
})

-- 加体力上限
jieying:addEffect(fk.BeforeMaxHpChanged, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and data.num > 0 and outside(target) and owners(player.room, target)[1] == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = data.num
    data:preventMaxHpChange()
    steal(player, target, "tj184__jieying_maxhp")
    player.room:changeMaxHp(player, n)
  end,
})

-- 额外的回合
jieying:addEffect(fk.PreTurnStart, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and data.reason ~= "game_rule" and owners(player.room, target)[1] == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.turn_end = true
    steal(player, target, "tj184__jieying_turn")
    player:gainAnExtraTurn(true, jieying.name)
  end,
})

-- 获得技能（获得后立即转给你）
jieying:addEffect(fk.EventAcquireSkill, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player or not outside(target) or owners(player.room, target)[1] ~= player then return false end
    local skill = data.skill
    local skel = skill:getSkeleton()
    if not skel or skel.name ~= skill.name or skill.name:endsWith("&") or skill:isEquipmentSkill(target) or
      skill.visible == false then
      return false
    end
    return target:hasSkill(skill.name, true) and not player:hasSkill(skill.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local name = data.skill.name
    steal(player, target, "tj184__jieying_skill")
    room:handleAddLoseSkills(target, "-" .. name)
    room:handleAddLoseSkills(player, name)
  end,
})

-- AI（锁定技内的分配）：标记先给敌人（手牌少、体力低的敌人更可能回合外回血/摸牌，不细分），人数不够再给其他角色；
-- 多出来的标记也优先给敌人
jieying:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local n = ai.data[4].num or 1
    local ts = ai:getEnabledTargets()
    local tos = table.filter(ts, function(p) return ai:isEnemy(p) end)
    for _, p in ipairs(ts) do
      if #tos >= n then break end
      if not table.contains(tos, p) then table.insert(tos, p) end
    end
    return table.slice(tos, 1, n + 1), 1
  end,
})

return jieying
