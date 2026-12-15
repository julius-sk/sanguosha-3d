-- General: 谋张让 (tj305__mouzhangrang) / Skill: 炎恐 (tj305__yankong)
-- adapted from sxrm/pkg/suspicion/skills/duibian.lua 与本包 part04 tj053__duibian（延时拼点 delayed pindian 流程，GPL-3.0）
-- 读法（见 status.json notes）：
-- * 每轮①②③各限一次；“唯一最多”只在其他角色中比较（牌面改为“唯一最多的其他角色”，用户 2026-12-13）。
-- * 先防止此伤害，与伤害来源延时拼点，再由原伤害来源对所选角色造成等量同属性伤害（转移）。
-- * 然后伤害来源可以令你将手牌补至 X 张（X 为你未废除且空着的装备栏数），并公开拼点结果；
--   若其赢，其可以令你失去 Y 点体力（Y 为本轮〖炎恐〗发动次数）并随机废除你一个装备栏。不公开则本回合结束时清理拼点牌。
local yankong = fk.CreateSkill{
  name = "tj305__yankong",
}

Fk:loadTranslationTable{
  ["tj305__yankong"] = "炎恐",
  [":tj305__yankong"] = "每轮每项各限一次，当你受到伤害时，你可以与伤害来源延时拼点并将此伤害转移至全场①体力值②手牌数③场上牌唯一最多的其他角色，此伤害来源可令你将手牌补至你的空余未废除装备栏数然后公开结果：若其赢，其可令你失去X点体力并随机废除你一个装备栏。(X为此技能本轮发动的次数）",

  ["#tj305__yankong-choice"] = "炎恐：你可以与 %dest 延时拼点，并将此伤害转移给某项唯一最多的其他角色",
  ["tj305__yankong_hp"] = "体力值唯一最多",
  ["tj305__yankong_hand"] = "手牌数唯一最多",
  ["tj305__yankong_field"] = "场上牌唯一最多",
  ["#tj305__yankong-show"] = "炎恐：是否令 %src 将手牌补至%arg张并公开拼点结果？若你赢，你可以令其失去体力并废除其一个装备栏",
  ["#tj305__yankong-punish"] = "炎恐：你赢了，是否令 %src 失去%arg点体力并随机废除其一个装备栏？",
}

local U = require "packages.utility.utility"

local OPTIONS = { "tj305__yankong_hp", "tj305__yankong_hand", "tj305__yankong_field" }
local VALUE = {
  function(p) return p.hp end,
  function(p) return p:getHandcardNum() end,
  function(p) return #p:getCardIds("ej") end,
}

---@return ServerPlayer?
local function uniqueMax(room, i, self)
  local best, who, tie = -math.huge, nil, false
  for _, p in ipairs(room.alive_players) do
    if p ~= self then
      local v = VALUE[i](p)
      if v > best then
        best, who, tie = v, p, false
      elseif v == best then
        tie = true
      end
    end
  end
  if tie then return nil end
  return who
end

local function available(player)
  local ret = {}
  local used = player:getTableMark("tj305__yankong_used-round")
  for i = 1, 3 do
    if not table.contains(used, i) then
      local who = uniqueMax(player.room, i, player)
      if who then table.insert(ret, i) end
    end
  end
  return ret
end

local function emptySlots(p)
  return math.max(0, #p:getAvailableEquipSlots() - #p:getCardIds("e"))
end

yankong:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yankong.name) and data.from and data.from ~= player and
      player:canPindian(data.from) and #available(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local choices = table.map(available(player), function(i) return OPTIONS[i] end)
    table.insert(choices, "Cancel")
    local all = table.simpleClone(OPTIONS)
    table.insert(all, "Cancel")
    local choice = player.room:askToChoice(player, {
      choices = choices, all_choices = all, skill_name = yankong.name,
      prompt = "#tj305__yankong-choice::" .. data.from.id,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.from }, idx = table.indexOf(OPTIONS, choice) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local idx = event:getCostData(self).idx
    room:addTableMark(player, "tj305__yankong_used-round", idx)
    local from = data.from
    local damage, damageType, card = data.damage, data.damageType, data.card
    data:preventDamage()
    local pindian = U.delayedPindian(player, { from }, yankong.name)
    local function later()
      local turn = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if turn then
        turn:addCleaner(function() U.delayedPindianCleaner(pindian) end)
      else
        U.delayedPindianCleaner(pindian)
      end
    end
    -- 转移
    local to = uniqueMax(room, idx, player)
    if to and to ~= player and not to.dead then
      room:damage{
        from = (from and not from.dead) and from or nil,
        to = to,
        damage = damage,
        damageType = damageType,
        card = card,
        skillName = yankong.name,
      }
    end
    if player.dead or from.dead then
      later()
      return
    end
    local x = emptySlots(player)
    if room:askToSkillInvoke(from, {
      skill_name = yankong.name,
      prompt = "#tj305__yankong-show:" .. player.id .. "::" .. x,
    }) then
      if player:getHandcardNum() < x then
        player:drawCards(x - player:getHandcardNum(), yankong.name)
      end
      pindian = U.delayedPindianDisplay(pindian)
      U.delayedPindianCleaner(pindian)
      local y = player:usedSkillTimes(yankong.name, Player.HistoryRound)
      if pindian.results[from] and pindian.results[from].winner == from and not player.dead and not from.dead and
        room:askToSkillInvoke(from, {
          skill_name = yankong.name,
          prompt = "#tj305__yankong-punish:" .. player.id .. "::" .. y,
        }) then
        room:loseHp(player, y, yankong.name)
        if not player.dead then
          local slots = player:getAvailableEquipSlots()
          if #slots > 0 then
            room:abortPlayerArea(player, table.random(slots))
          end
        end
      end
    else
      later()
    end
  end,
})

-- AI：张让——选一项使转移对象（唯一最多的其他角色）是敌人，否则不发动；
-- 伤害来源——是张让的敌人时，张让补牌不多于 1 张才公开，赢了就令其失去体力；是友方时只在能给张让补牌时公开，且不惩罚。
local OPT_VALUE = {
  tj305__yankong_hp = function(p) return p.hp end,
  tj305__yankong_hand = function(p) return p:getHandcardNum() end,
  tj305__yankong_field = function(p) return #p:getCardIds("ej") end,
}
yankong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player = ai.player
    for _, c in ipairs(ai.data[1]) do
      local f = OPT_VALUE[c]
      if f then
        local best, who, tie = -math.huge, nil, false
        for _, p in ipairs(player.room.alive_players) do
          if p ~= player then
            local v = f(p)
            if v > best then best, who, tie = v, p, false elseif v == best then tie = true end
          end
        end
        if who and not tie and ai:isEnemy(who) then return { c }, 1 end
      end
    end
    return { "Cancel" }, 0
  end,
})
yankong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local parts = prompt:split(":")
    local zr = ai.room:getPlayerById(tonumber(parts[2]) or -1)
    if not zr then return false end
    if prompt:startsWith("#tj305__yankong-punish") then return ai:isEnemy(zr) end
    local gift = (tonumber(parts[4]) or 0) - zr:getHandcardNum()
    if ai:isEnemy(zr) then return gift <= 1 end
    return gift > 0
  end,
})

return yankong
