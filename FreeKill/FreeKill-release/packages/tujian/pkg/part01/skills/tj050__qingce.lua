-- General: tj050__mouguanqiujian (谋毌丘俭)  Skill: tj050__qingce (清侧)
-- original
local qingce = fk.CreateSkill {
  name = "tj050__qingce",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj050__qingce"] = "清侧",
  [":tj050__qingce"] = "限定技，每个结束阶段，若你有废除的装备栏，你可以恢复所有废除的装备栏然后回复等量体力，然后你对等量名你的上家或下家起座位连续的角色造成一点雷电伤害。",

  ["#tj050__qingce-invoke"] = "清侧：你可以恢复所有装备栏并回复%arg点体力，然后对%arg名座位连续的角色各造成1点雷电伤害",
  ["#tj050__qingce-dir"] = "清侧：选择从哪一侧开始，对连续%arg名角色各造成1点雷电伤害",
  ["tj050__qingce_next"] = "从下家起",
  ["tj050__qingce_last"] = "从上家起",
}

local function sealedEquipSlots(player)
  return table.filter(player.sealedSlots, function(slot)
    return slot ~= Player.JudgeSlot
  end)
end

qingce:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qingce.name) and target.phase == Player.Finish and
      player:usedSkillTimes(qingce.name, Player.HistoryGame) == 0 and #sealedEquipSlots(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qingce.name,
      prompt = "#tj050__qingce-invoke:::"..#sealedEquipSlots(player),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local slots = sealedEquipSlots(player)
    local n = #slots
    if n == 0 then return end
    room:resumePlayerArea(player, slots)
    if player.dead then return end
    if player:isWounded() then
      room:recover{
        who = player,
        num = math.min(n, player:getLostHp()),
        recoverBy = player,
        skillName = qingce.name,
      }
      if player.dead then return end
    end
    -- other living players in seat order, starting with the next one
    local alive = table.simpleClone(room.alive_players)
    table.sort(alive, function(a, b) return a.seat < b.seat end)
    local idx = table.indexOf(alive, player)
    local others = {}
    for i = 1, #alive - 1 do
      table.insert(others, alive[(idx + i - 1) % #alive + 1])
    end
    if #others == 0 then return end
    local dir = "tj050__qingce_next"
    if #others > 1 then
      dir = room:askToChoice(player, {
        choices = {"tj050__qingce_next", "tj050__qingce_last"},
        skill_name = qingce.name,
        prompt = "#tj050__qingce-dir:::"..math.min(n, #others),
      })
    end
    local tos = {}
    for i = 1, math.min(n, #others) do
      if dir == "tj050__qingce_last" then
        table.insert(tos, others[#others + 1 - i])
      else
        table.insert(tos, others[i])
      end
    end
    room:doIndicate(player, tos)
    for _, p in ipairs(tos) do
      if not p.dead then
        room:damage{
          from = (not player.dead) and player or nil,
          to = p,
          damage = 1,
          damageType = fk.ThunderDamage,
          skillName = qingce.name,
        }
      end
    end
  end,
})

-- AI：算回复量（每点 2 分）和较好一侧前 n 名角色里敌人减队友（每人 2 分）；总分 ≥4，或体力 ≤2 且总分 >0 时发动。
-- 方向选敌人更多的一侧。
local function sideScore(ai, n, last)
  local player = ai.player
  local alive = table.simpleClone(ai.room.alive_players)
  table.sort(alive, function(a, b) return a.seat < b.seat end)
  local idx = table.indexOf(alive, player)
  local s = 0
  for i = 1, math.min(n, #alive - 1) do
    local p = last and alive[(idx - i - 1) % #alive + 1] or alive[(idx + i - 1) % #alive + 1]
    if ai:isEnemy(p) then s = s + 1 elseif ai:isFriend(p) then s = s - 1 end
  end
  return s
end

qingce:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local n = #sealedEquipSlots(player)
    local score = 2 * math.min(n, player:getLostHp()) + 2 * math.max(sideScore(ai, n, false), sideScore(ai, n, true))
    return score >= 4 or (player.hp <= 2 and score > 0)
  end,
})

qingce:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local n = tonumber((ai.data[6] or ""):split(":::")[2] or "") or 1
    if sideScore(ai, n, true) > sideScore(ai, n, false) then return { "tj050__qingce_last" }, 1 end
    return { "tj050__qingce_next" }, 1
  end,
})

return qingce
