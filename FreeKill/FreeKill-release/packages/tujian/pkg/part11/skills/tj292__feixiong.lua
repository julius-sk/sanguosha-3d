-- General: 军李傕郭汜 (tj292__junlijueguosi) / Skill: 飞熊 (tj292__feixiong)  -- original
local S = require "packages.tujian.pkg.summon_util"

local feixiong = fk.CreateSkill {
  name = "tj292__feixiong",
}

Fk:loadTranslationTable{
  ["tj292__feixiong"] = "飞熊",
  [":tj292__feixiong"] = "召唤技，游戏开始时，你可以在场上你指定的位置召唤1个“飞熊军”单位，体力4，计入座次和距离计算，无回合，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。“飞熊军”拥有技能“游勇”“挠楚”和“异能”。飞熊军为你可操控单位，你回复体力时，其回复等量体力。你立刻获得“飞熊军”获得的牌。",
  ["#tj292__feixiong-summon"] = "飞熊：你可以召唤“飞熊军”（选择一名角色，单位出现在其下家）",
  ["tj292__youji_at"] = "飞熊军游击中，隐藏位置：在下列角色的下家 —— ",
  ["tj292__youji_seat"] = "号位",
  ["#tj292__youji-appear"] = "%from 解除“游击”，在 %to 的下家现身",
}

local UNIT = "tj292__feixiongjun"
S.YOUJI = "@@tj292__youji"

--- 飞熊军是否「游击」中（隐座次）。游击中的单位在引擎里是死亡状态，但没有真正死亡。
function S.isHidden(unit)
  return unit.tj_youji_hidden == true
end

--- 单位的技能此刻能否生效：存活，或处于游击（引擎里算死亡）且召唤者还活着。
function S.unitActive(unit, skill_name)
  if not unit:hasSkill(skill_name, false, true) then return false end
  if not unit.dead then return true end
  local owner = S.ownerOf(unit)
  return S.isHidden(unit) and owner ~= nil and not owner.dead
end

local function tell(unit)
  -- 隐藏位置只告诉召唤者
  local owner = S.ownerOf(unit)
  local anchor = unit.tj_hidden_after
  if owner and anchor then
    owner:doNotify("ShowToast", Fk:translate("tj292__youji_at", "zh_CN") ..
      Fk:translate(anchor.general, "zh_CN") .. "（" .. anchor.seat .. Fk:translate("tj292__youji_seat", "zh_CN") .. "）")
  end
end

--- 飞熊军进入 / 解除「游击」。
--- 用户裁定（2026-12-13）：游击中的飞熊军在引擎里按「死亡」处理（不占座次、不计距离、不能被指定），
--- 但并没有真正死亡：不走死亡流程（不触发死亡时机、不清标记、不弃牌），体力、体力上限、护甲、牌、标记都原样保留；
--- 解除游击时在隐藏位置「重新召唤」出来（复活后恢复这些参数）。
--- 隐藏位置记在服务器端字段 unit.tj_hidden_after（它的上家），只有召唤者知道（挠楚判断「位于两者之间」用 S.seatOrder）。
--- 游击中 tj_is_unit 暂时清掉，免得 S.summon 把它当成可以重新上场的死亡单位。
function S.setYouji(unit, on)
  local room = unit.room
  if on == (unit:getMark(S.YOUJI) ~= 0) then return end
  if on then
    if unit.dead then return end
    local last = S.neighbors(unit)
    unit.tj_hidden_after = last
    room:setPlayerMark(unit, S.YOUJI, 1)
    unit.tj_youji_saved = { hp = unit.hp, maxHp = unit.maxHp, shield = unit.shield, chained = unit.chained, faceup = unit.faceup }
    unit.tj_youji_hidden = true
    unit.tj_is_unit = nil
    -- 「按死亡处理」：只改死亡状态和存活列表，不走 Death 事件
    room:setPlayerProperty(unit, "dead", true)
    table.removeOne(room.alive_players, unit)
    room:setPlayerMark(unit, S.PHOTO_HIDDEN, 1) -- 游击（隐身）中从场上拿掉
    tell(unit)
  else
    local saved = unit.tj_youji_saved or {}
    local order = S.seatOrder(unit)
    local i = table.indexOf(order, unit)
    local anchor = order[(i - 2) % #order + 1]
    room:setPlayerMark(unit, S.YOUJI, 0)
    room:setPlayerMark(unit, S.PHOTO_HIDDEN, 0)
    unit.tj_hidden_after = nil
    unit.tj_youji_hidden = nil
    unit.tj_youji_saved = nil
    unit.tj_is_unit = true
    if unit.dead then
      if anchor and anchor ~= unit and anchor.next ~= unit then
        room:moveSeatToNext(unit, anchor, false)
      end
      room:revivePlayer(unit, false, "tj292__youji")
      -- 复活会把体力回满，这里恢复游击前的参数
      if saved.maxHp and unit.maxHp ~= saved.maxHp then room:setPlayerProperty(unit, "maxHp", saved.maxHp) end
      if saved.hp and unit.hp ~= saved.hp then room:setPlayerProperty(unit, "hp", saved.hp) end
      if saved.shield and unit.shield ~= saved.shield then room:setPlayerProperty(unit, "shield", saved.shield) end
      if saved.chained ~= nil and unit.chained ~= saved.chained then unit:setChainState(saved.chained) end
      if saved.faceup ~= nil and unit.faceup ~= saved.faceup then unit:turnOver() end
      room.alive_players = table.filter(room.players, function(p) return not p.dead end) -- 复活追加到末尾，这里按座次重排
    end
    room:sendLog{ type = "#tj292__youji-appear", from = unit.id, to = anchor and { anchor.id } or {}, toast = true }
  end
end

--- 游击中移动隐藏位置：dir = 1 向下家，-1 向上家
function S.shiftHidden(unit, dir)
  local order = S.seatOrder(unit)
  local n, i = #order, table.indexOf(order, unit)
  if n < 3 then return end
  -- 向下家移动一位：新的上家是原来的下家；向上家移动一位：新的上家是原来上家的上家
  unit.tj_hidden_after = dir > 0 and order[i % n + 1] or order[(i - 3) % n + 1]
  tell(unit)
end

--- 某召唤者的飞熊军：存活的，加上游击中的
local function feixiongUnits(player)
  return table.filter(player.room.players, function(p)
    return p:getMark(S.OWNER) == player.id and p.general == UNIT and (not p.dead or S.isHidden(p))
  end)
end

--- 「异能」：李傕郭汜发动技能时调用。解除飞熊军的游击；返回是否去掉「随机」。
function S.yineng(player, to)
  local ret = false
  for _, unit in ipairs(feixiongUnits(player)) do
    if S.unitActive(unit, "tj292__yineng") then
      S.setYouji(unit, false)
      if to and unit ~= to and unit:distanceTo(to) == 1 then ret = true end
    end
  end
  return ret
end

-- 飞熊军离场记录（用户 2026-12-14）：飞熊军真正死亡离场时，后台记下它的数据；李傕郭汜下次召唤飞熊军时，
-- 新的飞熊军带着这份记录回来。游击（隐座次）另有 S.setYouji 的保留机制，那里不走死亡流程，什么都不丢。
-- 记录在服务器端 room.tj_feixiong_records[召唤者 id]，每个召唤者一份；召唤者死亡时作废。
-- 记的内容：体力上限、护甲、横置/翻面、标记（不含召唤机制自己的标记和 -turn/-round/-phase 这类限时标记）、
-- 装备区的牌（死亡流程照常把它们弃置；回来时还在弃牌堆的那些重新装备上）。
-- 体力：死亡时是 0，记了没意义，回来时按召唤的 4 点体力（不超过记下的上限）。
-- 手牌：飞熊军不留牌（获得的牌立刻交给召唤者），判定区的牌不记。
local SYSTEM_MARKS = {
  [S.OWNER] = true, [S.UNIT_TAG] = true, [S.KEEP] = true, [S.BOUND] = true, [S.YOUJI] = true,
  [S.PHOTO_HIDDEN] = true, ["@@tj_summon_unit"] = true,
}

local function recordsOf(room)
  room.tj_feixiong_records = room.tj_feixiong_records or {}
  return room.tj_feixiong_records
end

--- 记下离场的飞熊军（死亡流程清标记、弃牌、清护甲之前调用）
function S.recordFeixiong(unit)
  local owner = S.ownerOf(unit)
  if not owner or owner.dead then return end
  local marks = {}
  for name, v in pairs(unit.mark) do
    if not SYSTEM_MARKS[name] and not name:find("-turn", 1, true) and not name:find("-round", 1, true) and
      not name:find("-phase", 1, true) then
      marks[name] = v
    end
  end
  recordsOf(unit.room)[owner.id] = {
    maxHp = unit.maxHp, shield = unit.shield, chained = unit.chained, faceup = unit.faceup,
    marks = marks, equips = table.simpleClone(unit:getCardIds("e")),
  }
end

--- 新召唤出来的飞熊军套用召唤者名下的离场记录（用掉即清）
function S.restoreFeixiong(owner, unit)
  local room = owner.room
  local rec = recordsOf(room)[owner.id]
  if not rec then return end
  recordsOf(room)[owner.id] = nil
  if rec.maxHp and rec.maxHp > 0 then
    room:setPlayerProperty(unit, "maxHp", rec.maxHp)
    room:setPlayerProperty(unit, "hp", math.min(4, rec.maxHp))
  end
  if (rec.shield or 0) > 0 then room:changeShield(unit, rec.shield - unit.shield) end
  for name, v in pairs(rec.marks or {}) do room:setPlayerMark(unit, name, v) end
  if rec.chained and not unit.chained then unit:setChainState(true) end
  if rec.faceup == false and unit.faceup then unit:turnOver() end
  for _, id in ipairs(rec.equips or {}) do
    if room:getCardArea(id) == Card.DiscardPile and unit:canMoveCardIntoEquip(id, false) then
      room:moveCardIntoEquip(unit, id, feixiong.name, false, owner)
    end
  end
end

S.summoners[feixiong.name] = function(player)
  local pos = S.askPosition(player, feixiong.name, "#tj292__feixiong-summon", true)
  if not pos then return nil end
  local unit = S.summon(player, UNIT, { after = pos, hp = 4, maxHp = 4, keep = true })
  if not unit then
    S.fullLog(player)
  else
    S.restoreFeixiong(player, unit)
  end
  return unit
end

feixiong:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(feixiong.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, feixiong.name)
  end,
})

feixiong:addEffect(fk.HpRecover, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(feixiong.name) and
      table.find(feixiongUnits(player), function(u) return u:isWounded() end) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, unit in ipairs(feixiongUnits(player)) do
      if unit:isWounded() then
        if unit.dead then
          -- 游击中（引擎里算死亡）：直接记在保留的体力上，现身时带回来
          local saved = unit.tj_youji_saved
          local hp = math.min(unit.maxHp, unit.hp + data.num)
          room:setPlayerProperty(unit, "hp", hp)
          if saved then saved.hp = hp end
        else
          room:recover{ who = unit, num = data.num, recoverBy = player, skillName = feixiong.name }
        end
      end
    end
  end,
})

-- 飞熊军真正死亡（不是游击）：在死亡流程清标记、弃牌之前记下数据
feixiong:addEffect(fk.BeforeGameOverJudge, {
  can_refresh = function(self, event, target, player, data)
    return target ~= player and target.general == UNIT and target:getMark(S.OWNER) == player.id and
      player:hasSkill(feixiong.name, true) and not S.isHidden(target)
  end,
  on_refresh = function(self, event, target, player, data)
    S.recordFeixiong(target)
  end,
})

-- 召唤者死亡时离场记录作废
feixiong:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.room.tj_feixiong_records ~= nil and player.room.tj_feixiong_records[player.id] ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    player.room.tj_feixiong_records[player.id] = nil
  end,
})

-- 召唤者死亡时，游击中的飞熊军随之死亡：结束游击状态，清掉标记，座位以后可以给别的单位重新上场。
-- 飞熊军身上不会有牌（召唤规则：单位获得的牌立刻弃置，用户 2026-12-13 确认），下面的弃牌只是兜底。
feixiong:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.find(player.room.players, function(p)
      return S.isHidden(p) and p:getMark(S.OWNER) == player.id
    end) ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, unit in ipairs(room.players) do
      if S.isHidden(unit) and unit:getMark(S.OWNER) == player.id then
        unit.tj_youji_hidden = nil
        unit.tj_youji_saved = nil
        unit.tj_hidden_after = nil
        unit.tj_is_unit = true
        local ids = unit:getCardIds("hej")
        if #ids > 0 then
          room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, feixiong.name)
        end
        for name, _ in pairs(table.simpleClone(unit.mark)) do
          if name ~= S.PHOTO_HIDDEN then room:setPlayerMark(unit, name, 0) end
        end
      end
    end
  end,
})

-- AI：召唤位置选自己（飞熊军坐在自己下家，与“异能”的距离判断最近）。
feixiong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if table.contains(ai:getEnabledTargets(), ai.player) then return { ai.player }, 1 end
    return {}, 0
  end,
})

return feixiong
