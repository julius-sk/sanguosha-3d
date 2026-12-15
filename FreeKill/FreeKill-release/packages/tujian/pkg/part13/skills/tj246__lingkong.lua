-- General: 周妃 (tj246__zhoufei) / Skill: 灵箜 (tj246__lingkong)
-- original。读法（见 status.json notes）：
-- * “有牌被置于武将牌上” → 令一名角色摸一张牌；“有角色获得武将牌上的牌” → 令一名角色弃置一张牌。每次移牌各问一次。
-- * “失去 / 获得武将牌上的标记” 未实现：引擎没有“标记变化”的时机（partial）。
-- * 本回合发动过本技能（含本条），则本回合结束阶段开始时，你可以令一名手牌数为 X 的角色回复或失去1点体力。
local lingkong = fk.CreateSkill{
  name = "tj246__lingkong",
}

Fk:loadTranslationTable{
  ["tj246__lingkong"] = "灵箜",
  [":tj246__lingkong"] = "当有牌被置于武将牌上 / 当有角色获得一名角色武将牌上的牌时，或有角色失去 / 获得武将牌上的标记后，你可以令一名角色摸/弃置一张牌。发动此技能的回合的结束阶段开始时，你可以令一名手牌数为X的角色回复或失去1点体力（X为「箜」牌数）。",

  ["#tj246__lingkong-draw"] = "灵箜：有牌被置于武将牌上，你可以令一名角色摸一张牌",
  ["#tj246__lingkong-discard"] = "灵箜：有角色获得了武将牌上的牌，你可以令一名角色弃置一张牌",
  ["#tj246__lingkong-finish"] = "灵箜：你可以令一名手牌数为 %arg 的角色回复或失去1点体力",
  ["#tj246__lingkong-choice"] = "灵箜：令 %dest 回复或失去1点体力",
  ["tj246__lingkong_recover"] = "回复1点体力",
  ["tj246__lingkong_lose"] = "失去1点体力",
}

local function putOn(data)
  for _, move in ipairs(data) do
    if move.toArea == Card.PlayerSpecial and #move.moveInfo > 0 then return true end
  end
end

local function takeFrom(data)
  for _, move in ipairs(data) do
    if move.toArea == Card.PlayerHand then
      for _, info in ipairs(move.moveInfo) do
        if info.fromArea == Card.PlayerSpecial then return true end
      end
    end
  end
end

lingkong:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(lingkong.name) and putOn(data)
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = player.room.alive_players, min_num = 1, max_num = 1,
      skill_name = lingkong.name, prompt = "#tj246__lingkong-draw", cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    if not to.dead then to:drawCards(1, lingkong.name) end
  end,
})

lingkong:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(lingkong.name) and takeFrom(data) and
      table.find(player.room.alive_players, function(p) return not p:isNude() end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room.alive_players, function(p) return not p:isNude() end), min_num = 1, max_num = 1,
      skill_name = lingkong.name, prompt = "#tj246__lingkong-discard", cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    if not to.dead then
      player.room:askToDiscard(to, {
        min_num = 1, max_num = 1, include_equip = true,
        skill_name = lingkong.name, cancelable = false,
      })
    end
  end,
})

lingkong:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(lingkong.name) and target.phase == Player.Finish and target == player.room.current) then
      return false
    end
    if player:usedSkillTimes(lingkong.name, Player.HistoryTurn) == 0 then return false end
    local x = #player:getPile("tj246__kong")
    return table.find(player.room.alive_players, function(p) return p:getHandcardNum() == x end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = #player:getPile("tj246__kong")
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room.alive_players, function(p) return p:getHandcardNum() == x end),
      min_num = 1, max_num = 1,
      skill_name = lingkong.name, prompt = "#tj246__lingkong-finish:::" .. x, cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choices = { "tj246__lingkong_lose" }
    if to:isWounded() then table.insert(choices, 1, "tj246__lingkong_recover") end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "tj246__lingkong_recover", "tj246__lingkong_lose" },
      skill_name = lingkong.name,
      prompt = "#tj246__lingkong-choice::" .. to.id,
    })
    if choice == "tj246__lingkong_recover" then
      room:recover{ who = to, num = 1, recoverBy = player, skillName = lingkong.name }
    else
      room:loseHp(to, 1, lingkong.name)
    end
  end,
})

-- AI：摸牌给手牌最少的友方（含自己）；弃牌给牌最多的敌人；结束阶段让受伤友方回血，否则令敌人失去体力
lingkong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local tos = ai:getEnabledTargets()
    local function pick(filter, key)
      local list = table.filter(tos, filter)
      table.sort(list, function(a, b) return key(a) < key(b) end)
      return list[1]
    end
    local p
    if prompt:startsWith("#tj246__lingkong-draw") then
      p = pick(function(q) return ai:isFriend(q) end, function(q) return q:getHandcardNum() end)
    elseif prompt:startsWith("#tj246__lingkong-discard") then
      p = pick(function(q) return ai:isEnemy(q) end, function(q) return -#q:getCardIds("he") end)
    else
      p = pick(function(q) return ai:isFriend(q) and q:isWounded() end, function(q) return q.hp end) or
        pick(function(q) return ai:isEnemy(q) end, function(q) return q.hp end)
    end
    if p then return { p }, 1 end
    return {}, 0
  end,
})
lingkong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3]) or -1)
    if to and ai:isFriend(to) and table.contains(choices, "tj246__lingkong_recover") then
      return { "tj246__lingkong_recover" }, 1
    end
    return { "tj246__lingkong_lose" }, 1
  end,
})

return lingkong
