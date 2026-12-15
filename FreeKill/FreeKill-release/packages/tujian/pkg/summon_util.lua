-- 召唤技（summon skill）与阵法（formation）的公共函数。
-- 召唤单位 = 用引擎的 Room:summonPlayer 加到场上的一个人机角色，由召唤者操控；
-- 「无回合 / 立刻弃置获得的牌 / 召唤者死亡时一同死亡」由全局规则技能 tj_summon_rule 实现
-- （pkg/cards/skills/tj_summon_rule.lua）。
local S = {}

S.OWNER = "tj_summon_owner"   -- 单位上的标记：召唤者的 id（死亡流程会清掉）
-- 单位的身份标签：死亡/埋葬时不清除（标记名含 "-noclear"），不显示（不以 @ 开头），客户端也看得到。
-- 用户裁定 2026-12-14：玩家和召唤单位要有明确不同的标签；出局的单位可以被再次召唤（重用座位），
-- 只有真正的玩家出局后必须一直是死的。判断「这个座位是不是单位」（含已死亡的单位）用 S.isUnitSeat。
S.UNIT_TAG = "tj_unit-noclear"
S.KEEP = "tj_summon_keep"     -- 单位上的标记：获得的牌不弃置，改为交给召唤者（飞熊军）
S.BOUND = "tj_summon_bound"   -- 单位上的标记：召唤者死亡时一同死亡
S.SWAPPED = "tj_seat_swapped-round" -- 角色标记：本轮与召唤单位交换过座次
-- 带这个标记的角色在客户端从场上拿掉（photo 隐藏，其余 photo 重新排位；见 LunarLtk RoomModel/RoomBase 的 tujian patch）。
-- 用于死亡的召唤单位和游击中的飞熊军；单位重新上场时 S.summon 清空全部标记，photo 就回来了。
S.PHOTO_HIDDEN = "@@photo_hidden"

Fk:loadTranslationTable{
  ["@@photo_hidden"] = "离场",
}

--- 召唤单位的座次变化后。data = { who = 单位, swapped = 被越过/交换的角色列表, reason = 技能名 }
S.UnitSeatChanged = TriggerEvent:subclass("fk.TjUnitSeatChanged")

---@param p Player
function S.isUnit(p)
  return p:getMark(S.OWNER) ~= 0
end

--- 是不是召唤单位的座位（存活或已死亡都算；服务端和客户端都可用）。S.isUnit 只认存活的单位。
---@param p Player
function S.isUnitSeat(p)
  return p.tj_is_unit == true or p:getMark(S.UNIT_TAG) ~= 0 or p:getMark(S.OWNER) ~= 0
end

---@param p Player
---@return Player?
function S.ownerOf(p)
  local id = p:getMark(S.OWNER)
  if id ~= 0 then return Fk:currentRoom():getPlayerById(id) end
end

--- 某角色存活的召唤单位（可按单位武将名筛选）
---@param owner Player
---@param general? string
function S.unitsOf(owner, general)
  return table.filter(Fk:currentRoom().alive_players, function(p)
    return p:getMark(S.OWNER) == owner.id and (general == nil or p.general == general)
  end)
end

---@class TjSummonOpts
---@field after? ServerPlayer 单位成为它的下家（默认：召唤者）
---@field before? ServerPlayer 单位成为它的上家
---@field hp? integer
---@field maxHp? integer
---@field shield? integer
---@field keep? boolean 单位获得的牌交给召唤者而不是弃置
---@field bound? boolean 召唤者死亡时一同死亡，默认是

--- 召唤一个单位。场上已有 12 个座位且没有已死亡的单位可以重新上场时失败，返回 nil。
---@param owner ServerPlayer
---@param general string 单位的武将名
---@param opts? TjSummonOpts
---@return ServerPlayer?
function S.summon(owner, general, opts)
  opts = opts or {}
  local room = owner.room
  local anchor = opts.before
  if not anchor then
    local i = table.indexOf(room.players, opts.after or owner)
    anchor = room.players[i % #room.players + 1]
  end
  local role = owner.role
  if role == "lord" then
    role = "loyalist"
  elseif role == "renegade" and room.settings.gameMode == "sgs4v4_mode" then
    role = "rebel" -- 4v4：内奸位是另一队的首领，单位算作该队队员
  end
  -- 死亡的单位仍然占着一个座位（引擎不能删除角色），所以优先让一个已死亡的单位「重新上场」，
  -- 这样场上的座位数只取决于同时存活的单位数。
  local unit = table.find(room.players, function(p) return p.dead and p.tj_is_unit end)
  if unit then
    for name, _ in pairs(table.simpleClone(unit.mark)) do
      room:setPlayerMark(unit, name, 0)
    end
    if anchor == unit then anchor = room.players[table.indexOf(room.players, unit) % #room.players + 1] end
    room:moveSeatToNext(unit, anchor, true)
    room.alive_players = table.filter(room.players, function(p) return not p.dead end) -- 引擎换座后不重排存活列表，这里按座次重排
    room:revivePlayer(unit, false, "tj_summon")
    -- 复活会把角色追加到存活列表末尾，这里按座次重新排好
    room.alive_players = table.filter(room.players, function(p) return not p.dead end)
    unit:setInitController(owner._splayer)
    room:setPlayerProperty(unit, "role", role)
    room:changeHero(unit, general, false, false, false, true, false)
    if unit.shield > 0 then room:changeShield(unit, -unit.shield) end
    if unit.chained then unit:setChainState(false) end
  else
    if #room.players >= 12 then return nil end
    unit = room:summonPlayer(owner, anchor, { general = general, role = role, role_shown = true })
    if not unit then return nil end
    if unit.seat == 1 and #room.players > 1 then
      -- 插在一号位之前等于坐在最后一位，不改变一号位
      room:moveSeatTo(unit, #room.players)
      room.alive_players = table.filter(room.players, function(p) return not p.dead end) -- 引擎换座后不重排存活列表，这里按座次重排
    end
  end
  unit.tj_is_unit = true -- 服务器端记号：死亡后标记会被清掉，靠它找到可以重新上场的单位
  room:setPlayerMark(unit, S.UNIT_TAG, 1) -- 客户端也看得到、死亡后仍在的身份标签
  local g = Fk.generals[general]
  room:setPlayerProperty(unit, "kingdom", owner.kingdom)
  room:setPlayerProperty(unit, "maxHp", opts.maxHp or opts.hp or g.maxHp)
  room:setPlayerProperty(unit, "hp", opts.hp or g.hp)
  if (opts.shield or 0) > 0 then room:changeShield(unit, opts.shield) end
  room:setPlayerMark(unit, S.OWNER, owner.id)
  room:setPlayerMark(unit, "@@tj_summon_unit", 1)
  if opts.keep then room:setPlayerMark(unit, S.KEEP, 1) end
  if opts.bound ~= false then room:setPlayerMark(unit, S.BOUND, 1) end
  return unit
end

--- 各召唤技的「召唤效果」登记在这里，供其他技能再次发动（S.resummon(player, "技能名")）。
---@type table<string, fun(player: ServerPlayer): ServerPlayer?>
S.summoners = {}

function S.resummon(player, name)
  local f = S.summoners[name]
  if f and not player.dead then return f(player) end
end

--- 现在还能不能召唤
function S.canSummon(room)
  return #room.players < 12 or table.find(room.players, function(p) return p.dead and p.tj_is_unit end) ~= nil
end

--- 召唤失败（座位已满）时的提示
function S.fullLog(player)
  player.room:sendLog{ type = "#tj_summon-full", from = player.id, toast = true }
end

--- 「在场上你指定的位置」：让召唤者选一名角色，单位将坐在其下家。
---@param owner ServerPlayer
---@param skill_name string
---@param prompt? string
---@param cancelable? boolean
---@return ServerPlayer?
function S.askPosition(owner, skill_name, prompt, cancelable)
  local room = owner.room
  local tos = room:askToChoosePlayers(owner, {
    targets = room.alive_players,
    min_num = 1,
    max_num = 1,
    prompt = prompt or "#tj_summon-position",
    skill_name = skill_name,
    cancelable = cancelable or false,
  })
  return tos[1]
end

local function seatChanged(unit, swapped, reason)
  local room = unit.room
  for _, p in ipairs(swapped) do
    room:setPlayerMark(p, S.SWAPPED, 1)
  end
  room.logic:trigger(S.UnitSeatChanged, unit, { who = unit, swapped = swapped, reason = reason })
end

--- 单位的座次移动 1：dir = 1 与下家交换，dir = -1 与上家交换。
---@param unit ServerPlayer
---@param dir integer
---@param reason? string
function S.shift(unit, dir, reason)
  local room = unit.room
  if unit.dead or #room.alive_players < 2 then return end
  local other = dir > 0 and unit:getNextAlive() or unit:getLastAlive()
  if other == unit then return end
  room:swapSeat(unit, other)
  room.alive_players = table.filter(room.players, function(p) return not p.dead end) -- 引擎换座后不重排存活列表，这里按座次重排
  seatChanged(unit, { other }, reason)
end

--- 把单位移到 target 的下家（is_last 为真则移到上家）。越过的角色算作与其交换过座次。
---@param unit ServerPlayer
---@param target ServerPlayer
---@param is_last? boolean
---@param reason? string
function S.moveNextTo(unit, target, is_last, reason)
  local room = unit.room
  if unit.dead or target == unit then return end
  if (not is_last and target:getNextAlive() == unit) or (is_last and target:getLastAlive() == unit) then return end
  -- 顺时针从单位走到目标位置，记录越过的存活角色
  local passed, p = {}, unit:getNextAlive()
  while p ~= unit do
    if is_last and p == target then break end
    table.insert(passed, p)
    if not is_last and p == target then break end
    p = p:getNextAlive()
  end
  room:moveSeatToNext(unit, target, is_last)
  room.alive_players = table.filter(room.players, function(p) return not p.dead end) -- 引擎换座后不重排存活列表，这里按座次重排
  seatChanged(unit, passed, reason)
end

--- 让召唤者把单位移到任意位置（选一名角色，坐到其下家）。
function S.askMove(owner, unit, skill_name, prompt)
  local room = owner.room
  local targets = table.filter(room.alive_players, function(p)
    return p ~= unit and p:getNextAlive() ~= unit
  end)
  if #targets == 0 then return false end
  local tos = room:askToChoosePlayers(owner, {
    targets = targets, min_num = 1, max_num = 1,
    prompt = prompt or "#tj_summon-move", skill_name = skill_name, cancelable = true,
  })
  if #tos == 0 then return false end
  S.moveNextTo(unit, tos[1], false, skill_name)
  return true
end

--- 让召唤者把单位的座次向上家或下家移动 1。
function S.askShift(owner, unit, skill_name)
  local room = owner.room
  local choice = room:askToChoice(owner, {
    choices = { "tj_summon_shift_last", "tj_summon_shift_next", "Cancel" },
    skill_name = skill_name,
    prompt = "#tj_summon-shift:" .. unit.id,
  })
  if choice == "Cancel" then return false end
  S.shift(unit, choice == "tj_summon_shift_next" and 1 or -1, skill_name)
  return true
end

--- 两名角色交换座次（张宝与影兵）。
function S.swap(a, b, reason)
  local room = a.room
  room:swapSeat(a, b)
  room.alive_players = table.filter(room.players, function(p) return not p.dead end) -- 引擎换座后不重排存活列表，这里按座次重排
  local unit, other = S.isUnit(a) and a or b, S.isUnit(a) and b or a
  seatChanged(unit, { other }, reason)
end

------------------------------------------------------------------------
-- 阵法（国战规则，按势力判断）：存活角色数不少于 4 时才成立
------------------------------------------------------------------------

local function sameSide(a, b)
  return a.kingdom == b.kingdom and a.kingdom ~= "unknown"
end

local function formationOn()
  return #Fk:currentRoom().alive_players >= 4
end

--- 与 player 处于同一队列的其他角色（座次连续的同势力角色）；不成队列时为空表
---@param player Player
---@return Player[]
function S.formation(player)
  if not formationOn() or player.dead then return {} end
  local ret, p = {}, player
  while true do
    p = p:getNextAlive()
    if p == player or not sameSide(p, player) then break end
    table.insert(ret, p)
  end
  p = player
  while true do
    p = p:getLastAlive()
    if p == player or table.contains(ret, p) or not sameSide(p, player) then break end
    table.insert(ret, p)
  end
  return ret
end

--- target 是否与 player 处于同一队列（target == player 时：player 是否在某个队列中）
function S.inFormation(player, target)
  local f = S.formation(player)
  if target == player then return #f > 0 end
  return table.contains(f, target)
end

--- player 是否正在围攻 victim（player 与 victim 相邻，victim 另一侧是 player 的同势力角色）。
--- 返回围攻关系中的另一名围攻角色。
---@return Player?
function S.siegePartner(player, victim)
  if not formationOn() or player.dead or victim.dead or player == victim or sameSide(player, victim) then return nil end
  local other
  if player:getNextAlive() == victim then
    other = victim:getNextAlive()
  elseif victim:getNextAlive() == player then
    other = victim:getLastAlive()
  end
  if other and other ~= player and other ~= victim and sameSide(other, player) then return other end
end

--- 按座次找 player 的上家和下家（player 自己已死亡时也能用）
---@return Player? last, Player? next
function S.neighbors(player)
  local players = Fk:currentRoom().players
  local n, i = #players, table.indexOf(players, player)
  local last, nxt
  for k = 1, n - 1 do
    local p = players[(i - 1 + k) % n + 1]
    if not p.dead then nxt = p break end
  end
  for k = 1, n - 1 do
    local p = players[(i - 1 - k) % n + 1]
    if not p.dead then last = p break end
  end
  return last, nxt
end

--- 座次顺序（存活、未被调离的角色）。处于「隐座次」的单位（见飞熊军的游击）不占座次，
--- 但这里把它按隐藏位置插回去，用于判断它是否位于两名角色之间。仅服务器端可用。
---@param with? Player 要插回去的隐座次单位
function S.seatOrder(with)
  local order = table.filter(Fk:currentRoom().players, function(q) return not q.dead and not q:isRemoved() end)
  if with and with.tj_hidden_after and not table.contains(order, with) then
    local anchor = with.tj_hidden_after
    if anchor.dead or anchor:isRemoved() then
      -- 记下的上家已不在场：顺着座次往前找第一个还在场的角色
      local players = Fk:currentRoom().players
      local n, i = #players, table.indexOf(players, anchor)
      for k = 1, n - 1 do
        local q = players[(i - 1 - k) % n + 1]
        if table.contains(order, q) then anchor = q break end
      end
    end
    local i = table.indexOf(order, anchor)
    table.insert(order, (i > 0 and i or #order) + 1, with)
  end
  return order
end

--- p 是否位于 a 与 b 的「唯一最小路径」之间（沿座次较短的一侧，两侧等长时不算）
function S.between(p, a, b)
  local alive = S.seatOrder(p)
  local n = #alive
  local ia, ib, ip = table.indexOf(alive, a), table.indexOf(alive, b), table.indexOf(alive, p)
  if ia < 1 or ib < 1 or ip < 1 or p == a or p == b then return false end
  local cw = (ib - ia) % n       -- 从 a 顺时针到 b 的步数
  local ccw = n - cw
  if cw == ccw then return false end
  local d = (ip - ia) % n
  if cw < ccw then return d < cw end
  return d > cw
end

Fk:loadTranslationTable{
  ["@@tj_summon_unit"] = "召唤单位",
  ["#tj_summon-full"] = "%from 的召唤失败：场上座位已满（最多12个）",
  ["#tj_summon-position"] = "召唤：选择一名角色，召唤单位将出现在其下家",
  ["#tj_summon-move"] = "你可以移动召唤单位：选择一名角色，单位将移到其下家",
  ["#tj_summon-shift"] = "你可以将 %src 的座次移动1",
  ["tj_summon_shift_last"] = "向上家移动",
  ["tj_summon_shift_next"] = "向下家移动",
}

return S
