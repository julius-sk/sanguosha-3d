-- General: tj050__mouguanqiujian (谋毌丘俭)  Skill: tj050__zhengrong (征荣)
-- original ("diaoli" state modelled on hegemony/pkg/strategic_advantage/skills/lure_tiger.lua, GPL-3.0)
local zhengrong = fk.CreateSkill {
  name = "tj050__zhengrong",
}

Fk:loadTranslationTable{
  ["tj050__zhengrong"] = "征荣",
  [":tj050__zhengrong"] = "每回合限一次，当你使用伤害牌/受到伤害结算后，你可以废除自己一个装备栏，然后对你与伤害牌目标/伤害来源之间最短路径上的所有其他角色依次选择执行一项：1.造成一点火焰伤害且令其摸一张牌； 2.获得其区域内的一张牌且其进入“调离”。",

  ["#tj050__zhengrong-slot"] = "征荣：你可以废除一个装备栏，对你与 %dest 之间最短路径上的角色依次执行效果",
  ["#tj050__zhengrong-target"] = "征荣：选择此牌的一名目标，以确定路径",
  ["#tj050__zhengrong-dir"] = "征荣：两侧路径等长，选择方向",
  ["tj050__zhengrong_next"] = "下家方向",
  ["tj050__zhengrong_last"] = "上家方向",
  ["#tj050__zhengrong-choice"] = "征荣：选择对 %dest 执行的一项",
  ["tj050__zhengrong1"] = "对其造成1点火焰伤害，其摸一张牌",
  ["tj050__zhengrong2"] = "获得其区域内一张牌，其进入“调离”",
  ["@@tj050__diaoli-turn"] = "调离",
  ["#tj050__diaoli-prevent"] = "%to 处于“调离”状态，防止了体力变化",
}

local slot_choices = {"WeaponSlot", "ArmorSlot", "DefensiveRideSlot", "OffensiveRideSlot", "TreasureSlot"}
local slot_subtypes = {
  Card.SubtypeWeapon, Card.SubtypeArmor, Card.SubtypeDefensiveRide, Card.SubtypeOffensiveRide, Card.SubtypeTreasure,
}

-- other living players in seat order, starting with the player's next
local function ring(room, player)
  local alive = table.simpleClone(room.alive_players)
  table.sort(alive, function(a, b) return a.seat < b.seat end)
  local idx = table.indexOf(alive, player)
  if idx < 1 then return {} end
  local ret = {}
  for i = 1, #alive - 1 do
    table.insert(ret, alive[(idx + i - 1) % #alive + 1])
  end
  return ret
end

-- the two candidate paths (towards next / towards last), each ending with `to`
local function paths(room, player, to)
  local others = ring(room, player)
  local idx = table.indexOf(others, to)
  if idx < 1 then return {}, {} end
  local forward, backward = {}, {}
  for i = 1, idx do
    table.insert(forward, others[i])
  end
  for i = #others, idx, -1 do
    table.insert(backward, others[i])
  end
  return forward, backward
end

local function candidates(event, player, data)
  if event == fk.Damaged then
    if data.from and data.from ~= player and not data.from.dead then
      return {data.from}
    end
    return {}
  end
  return table.filter(data.tos or {}, function(p)
    return p ~= player and not p.dead
  end)
end

local spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(zhengrong.name) or
      player:usedSkillTimes(zhengrong.name, Player.HistoryTurn) > 0 or
      #player:getAvailableEquipSlots() == 0 then return false end
    if event == fk.CardUseFinished and not data.card.is_damage_card then return false end
    return #candidates(event, player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = candidates(event, player, data)
    if #tos == 0 then return false end
    local choices = {}
    for i = 1, 5 do
      if #player:getAvailableEquipSlots(slot_subtypes[i]) > 0 then
        table.insert(choices, slot_choices[i])
      end
    end
    if #choices == 0 then return false end
    table.insert(choices, "Cancel")
    local all_choices = table.simpleClone(slot_choices)
    table.insert(all_choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = zhengrong.name,
      prompt = "#tj050__zhengrong-slot::"..tos[1].id,
    })
    if choice == nil or choice == "" or choice == "Cancel" then return false end
    event:setCostData(self, {choice = choice})
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:abortPlayerArea(player, {event:getCostData(self).choice})
    if player.dead then return end
    local tos = candidates(event, player, data)
    if #tos == 0 then return end
    local to = tos[1]
    if #tos > 1 then
      local chosen = room:askToChoosePlayers(player, {
        targets = tos,
        min_num = 1,
        max_num = 1,
        prompt = "#tj050__zhengrong-target",
        skill_name = zhengrong.name,
        cancelable = false,
      })
      if chosen and #chosen > 0 then to = chosen[1] end
    end
    local forward, backward = paths(room, player, to)
    local path = forward
    if #backward < #forward then
      path = backward
    elseif #backward == #forward and #forward > 0 and forward[1] ~= backward[1] then
      local dir = room:askToChoice(player, {
        choices = {"tj050__zhengrong_next", "tj050__zhengrong_last"},
        skill_name = zhengrong.name,
        prompt = "#tj050__zhengrong-dir",
      })
      if dir == "tj050__zhengrong_last" then path = backward end
    end
    for _, p in ipairs(path) do
      if player.dead then break end
      if not p.dead then
        local choices = {"tj050__zhengrong1"}
        if not p:isAllNude() then
          table.insert(choices, "tj050__zhengrong2")
        end
        local choice = choices[1]
        if #choices > 1 then
          choice = room:askToChoice(player, {
            choices = choices,
            skill_name = zhengrong.name,
            prompt = "#tj050__zhengrong-choice::"..p.id,
          })
        end
        room:doIndicate(player, {p})
        if choice == "tj050__zhengrong2" then
          local id = room:askToChooseCard(player, {
            target = p,
            flag = "hej",
            skill_name = zhengrong.name,
          })
          if id then
            room:obtainCard(player, id, false, fk.ReasonPrey, player, zhengrong.name)
          end
          if not p.dead then
            room:setPlayerMark(p, "@@tj050__diaoli-turn", 1)
            room:setPlayerMark(p, MarkEnum.PlayerRemoved .. "-turn", 1)
          end
        else
          room:damage{
            from = player,
            to = p,
            damage = 1,
            damageType = fk.FireDamage,
            skillName = zhengrong.name,
          }
          if not p.dead then
            p:drawCards(1, zhengrong.name)
          end
        end
      end
    end
  end,
}

zhengrong:addEffect(fk.CardUseFinished, spec)
zhengrong:addEffect(fk.Damaged, spec)

-- "diaoli" (removed from play until end of turn): cannot use cards, cannot be targeted,
-- no damage / hp loss / recovery
zhengrong:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:getMark("@@tj050__diaoli-turn") > 0
  end,
  is_prohibited = function(self, from, to, card)
    return to and card and to:getMark("@@tj050__diaoli-turn") > 0
  end,
})

local function preventLog(player)
  player.room:sendLog{
    type = "#tj050__diaoli-prevent",
    to = {player.id},
  }
end

-- AI：最短路径（等长取敌人多的一侧）上敌人多于队友才发动；废除装备栏优先选空栏（宝物、进攻马、防御马、武器、防具），
-- 要废掉有装备的栏时需路径上至少两名敌人。对敌人选火焰伤害，对队友/其他人选拿一张牌（队友进入“调离”也免伤）。
local function pathScore(ai, path)
  local s = 0
  for _, p in ipairs(path) do
    if ai:isEnemy(p) then s = s + 1 elseif ai:isFriend(p) then s = s - 1 end
  end
  return s
end
local function bestPath(ai, to)
  local forward, backward = paths(ai.room, ai.player, to)
  if #backward < #forward then return backward, "tj050__zhengrong_last" end
  if #backward == #forward and pathScore(ai, backward) > pathScore(ai, forward) then
    return backward, "tj050__zhengrong_last"
  end
  return forward, "tj050__zhengrong_next"
end

zhengrong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    local prompt = ai.data[6] or ""
    if prompt:startsWith("#tj050__zhengrong-slot") then
      local id = tonumber(prompt:split("::")[2] or "")
      local to = id and ai.room:getPlayerById(id)
      if not to then return { "Cancel" }, 0 end
      local s = pathScore(ai, (bestPath(ai, to)))
      if s <= 0 then return { "Cancel" }, 0 end
      for _, i in ipairs({ 5, 4, 3, 1, 2 }) do
        if table.contains(choices, slot_choices[i]) and #player:getEquipments(slot_subtypes[i]) == 0 then
          return { slot_choices[i] }, 1
        end
      end
      if s >= 2 then
        for _, c in ipairs(choices) do
          if c ~= "Cancel" then return { c }, 1 end
        end
      end
      return { "Cancel" }, 0
    elseif prompt:startsWith("#tj050__zhengrong-dir") then
      -- 两侧等长时目标必在正对面
      local others = ring(ai.room, player)
      local to = others[(#others + 1) // 2]
      if to then
        local _, dir = bestPath(ai, to)
        return { dir }, 1
      end
      return { "tj050__zhengrong_next" }, 1
    elseif prompt:startsWith("#tj050__zhengrong-choice") then
      local to = ai.room:getPlayerById(tonumber(prompt:split("::")[2]))
      if to and ai:isEnemy(to) then return { "tj050__zhengrong1" }, 1 end
      if table.contains(choices, "tj050__zhengrong2") then return { "tj050__zhengrong2" }, 1 end
    end
    return { choices[1] }, 0
  end,
})

zhengrong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_s
    for _, p in ipairs(ai:getEnabledTargets()) do
      local s = pathScore(ai, (bestPath(ai, p)))
      if best_s == nil or s > best_s then best, best_s = p, s end
    end
    return { best }, 1
  end,
})

zhengrong:addEffect(fk.PreHpRecover, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj050__diaoli-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventRecover()
  end,
})

zhengrong:addEffect(fk.PreHpLost, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj050__diaoli-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventHpLost()
    preventLog(player)
  end,
})

zhengrong:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj050__diaoli-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventDamage()
    preventLog(player)
  end,
})

return zhengrong
