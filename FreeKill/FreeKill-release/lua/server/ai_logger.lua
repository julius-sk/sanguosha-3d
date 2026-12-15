-- SPDX-License-Identifier: GPL-3.0-or-later
-- AI 训练数据记录器（服务器端）：把每局的每个决策点写成一行 JSON（JSONL）。
--
-- 默认关闭。开启：游戏根目录存在文件 ai_data.enable，或环境变量 FK_AI_LOG=1
-- （FK_AI_LOG=0 强制关闭）。代码里也可以设 AILogger.force = true/false。
-- 输出：server/ai_data/YYYY-MM-DD/<局id>.jsonl，一局一个文件。说明见 server/ai_data/README.md。
--
-- 设计约束：
--  * 只读游戏状态，不调用任何会改变状态 / 消耗房间随机数的函数，不碰 math.random；
--  * 所有对外函数都用 pcall 包住，任何错误（包括写文件失败）都被吞掉，绝不影响游戏；
--  * 关闭时每个房间只检查一次开关，之后每次请求只多一次表查找。
--
-- 本模块必须在 lua/freekill.lua 沙箱化 io/os 之前被 require（freekill.lua 里已加），
-- 这样才能拿到可写的 io.open、os.getenv、os.execute。拿到的函数只留在本文件的局部变量里，
-- 写入路径固定在 server/ai_data/ 下，文件名由本模块生成。

local M = {}
M.VERSION = 1

-- 沙箱化之前的原始函数（若在沙箱之后才加载，这些拿到的是受限版本，写文件会失败并被吞掉）
local raw_open = io and io.open
local raw_getenv = os and os.getenv
local raw_execute = os and os.execute
local os_date, os_time, os_clock = os.date, os.time, os.clock
local is_windows = (package and package.config or "/"):sub(1, 1) == "\\"

local ROOT_DIR = "server/ai_data"
local FLUSH_EVERY = 50     -- 每写这么多行 flush 一次
local PRESTART_MAX = 400   -- game_start 之前最多缓存的行数，超过就先写 game_start
local MAX_DEPTH = 7        -- JSON 化时的最大嵌套层数
local MAX_ITEMS = 300      -- 每个表最多输出的元素个数
local MAX_STR = 4000       -- 每个字符串最多字节数

---@type table<any, table|false>
local states = setmetatable({}, { __mode = "k" })
local game_counter = 0
local proc_tag = (tostring(M):match("0x(%x+)") or tostring(M):match("(%x+)$") or "0"):sub(-5)

M.force = nil -- true/false 时覆盖文件 / 环境变量开关（测试用）

---------------------------------------------------------------------------
-- JSON 编码（自带：要能容忍 Lua 里各种奇怪的值，且一次遍历完成）
---------------------------------------------------------------------------

local esc_map = { ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b', ['\f'] = '\\f',
  ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
local function escChar(c)
  return esc_map[c] or string.format("\\u%04x", c:byte())
end

local function encStr(s, out)
  if #s > MAX_STR then s = s:sub(1, MAX_STR) end
  if not utf8.len(s) then
    -- 非法 UTF-8（如 cbor 二进制）：把高位字节换成 '?'，保证整行是合法 JSON
    s = s:gsub("[\128-\255]", "?")
  end
  out[#out + 1] = '"' .. s:gsub('[%c"\\]', escChar) .. '"'
end

local Player_class, Card_class -- 运行时取（模块加载时这些类可能还没定义）

local encode
encode = function(v, out, depth, seen)
  local tv = type(v)
  if tv == "string" then
    encStr(v, out)
  elseif tv == "number" then
    if v ~= v or v == math.huge or v == -math.huge then
      out[#out + 1] = "null"
    elseif math.type(v) == "integer" then
      out[#out + 1] = string.format("%d", v)
    elseif v == math.floor(v) and math.abs(v) < 2^53 then
      out[#out + 1] = string.format("%d", math.floor(v))
    else
      out[#out + 1] = string.format("%.10g", v)
    end
  elseif tv == "boolean" then
    out[#out + 1] = v and "true" or "false"
  elseif tv == "nil" then
    out[#out + 1] = "null"
  elseif tv == "table" then
    -- middleclass 实例：角色 -> {"pid":id}，牌 -> {"cid":id,"name":..}，其它 -> 字符串
    if rawget(v, "class") ~= nil or (getmetatable(v) and v.class ~= nil and v.isInstanceOf ~= nil) then
      Player_class = Player_class or Player
      Card_class = Card_class or Card
      if Player_class and v.isInstanceOf and v:isInstanceOf(Player_class) then
        out[#out + 1] = string.format('{"pid":%d}', tonumber(v.id) or 0)
        return
      elseif Card_class and v.isInstanceOf and v:isInstanceOf(Card_class) then
        out[#out + 1] = string.format('{"cid":%d,"name":', tonumber(v.id) or 0)
        encStr(tostring(v.name), out)
        out[#out + 1] = "}"
        return
      end
      encStr(tostring(v), out)
      return
    end
    if depth >= MAX_DEPTH then out[#out + 1] = '"<deep>"' return end
    if seen[v] then out[#out + 1] = '"<cycle>"' return end
    seen[v] = true
    local n = #v
    local is_array = true
    local count = 0
    for k in pairs(v) do
      count = count + 1
      if math.type(k) ~= "integer" or k < 1 or k > n then is_array = false break end
    end
    if count ~= n then is_array = false end -- 有空洞的数组按对象输出（键为字符串）
    if is_array then
      out[#out + 1] = "["
      for i = 1, math.min(n, MAX_ITEMS) do
        if i > 1 then out[#out + 1] = "," end
        encode(v[i], out, depth + 1, seen)
      end
      out[#out + 1] = "]"
    else
      -- 键排序，保证输出稳定（便于 diff）；键一律转成字符串
      local keys = {}
      for k in pairs(v) do
        local tk = type(k)
        if tk == "string" or tk == "number" or tk == "boolean" then keys[#keys + 1] = k end
      end
      table.sort(keys, function(a, b)
        local ta, tb = type(a), type(b)
        if ta ~= tb then return ta < tb end
        if ta == "boolean" then return (a and 1 or 0) < (b and 1 or 0) end
        return a < b
      end)
      out[#out + 1] = "{"
      for i = 1, math.min(#keys, MAX_ITEMS) do
        local k = keys[i]
        if i > 1 then out[#out + 1] = "," end
        encStr(tostring(k), out)
        out[#out + 1] = ":"
        encode(v[k], out, depth + 1, seen)
      end
      out[#out + 1] = "}"
    end
    seen[v] = nil
  else
    encStr(tostring(v), out) -- function / userdata / thread
  end
end

local function toJson(v)
  local out = {}
  encode(v, out, 0, {})
  return table.concat(out)
end
M.toJson = toJson

---------------------------------------------------------------------------
-- 局面信息
---------------------------------------------------------------------------

local suit_letter = { "s", "c", "h", "d", "" } -- Card.Spade=1 Club=2 Heart=3 Diamond=4 NoSuit=5

--- 一张牌 -> [id, 牌名, 花色(s/c/h/d/""), 点数]；被锁定视为技改过的牌追加第 5 项 = 原牌名
local function cardInfo(id, virt)
  if type(id) ~= "number" then return id end
  local c = Fk:getCardById(id)
  if not c then return { id } end
  local name = virt and virt.name or c.name
  local ret = { id, name, suit_letter[c.suit] or "", c.number }
  local real = Fk:getCardById(id, true)
  if real and real.name ~= name then ret[5] = real.name end
  return ret
end
M.cardInfo = cardInfo

local function cardList(ids, player)
  local ret = {}
  for i, id in ipairs(ids or {}) do
    ret[i] = cardInfo(id, player and player:getVirtualEquip(id) or nil)
  end
  return ret
end

local function phaseName(phase)
  if phase == nil then return nil end
  local s = Util.PhaseStrMapper(phase)
  return s and s:gsub("^phase_", "") or tostring(phase)
end

local state_names = { [0] = "invalid", "online", "trust", "run", "leave", "robot", "offline" }

--- 控制方式：robot = 电脑（人机），trust = 托管，human = 在线真人，offline = 掉线/逃跑
local function ctrlKind(p)
  local sp = p.serverplayer
  local st = sp and sp:getState()
  if st == fk.Player_Robot or (p.id or 0) < 0 then return "robot" end
  if st == fk.Player_Trust then return "trust" end
  if st == fk.Player_Online then return "human" end
  return state_names[st] or tostring(st)
end

local function modeState(room)
  return room.logic and room.logic.sgs4v4 or nil
end

local function playerSnap(room, p, mst)
  local skills = {}
  for _, s in ipairs(p.player_skills or {}) do
    local n = s.name
    if n and not n:startsWith("#") then skills[#skills + 1] = n end
  end
  local piles = {}
  for name, ids in pairs(p.special_cards or {}) do
    if #ids > 0 then piles[name] = cardList(ids) end
  end
  local ret = {
    seat = p.seat, id = p.id, role = p.role, alive = not p.dead,
    general = p.general, deputy = (p.deputyGeneral ~= "" and p.deputyGeneral or nil),
    kingdom = p.kingdom, hp = p.hp, maxHp = p.maxHp, shield = p.shield,
    chained = p.chained, faceup = p.faceup, dying = p.dying or nil, rest = (p.rest or 0) > 0 and p.rest or nil,
    role_shown = p.role_shown,
    h = cardList(p:getCardIds("h")),
    e = cardList(p:getCardIds("e"), p),
    j = cardList(p:getCardIds("j"), p),
    piles = next(piles) and piles or nil,
    marks = next(p.mark or {}) and p.mark or nil,
    skills = skills,
    ctrl = ctrlKind(p),
  }
  if mst then -- 4v4：备用武将 / 是否待换将
    ret.backup = mst.backup and mst.backup[p.id] or nil
    ret.pending_swap = mst.pending and mst.pending[p.id] or nil
  end
  return ret
end

local function turnCount(room)
  local rec = room.logic and room.logic.event_recorder
  local t = rec and GameEvent and GameEvent.Turn and rec[GameEvent.Turn]
  return t and #t or 0
end

--- 全知视角局面快照（精简版）
local function snapshot(room)
  local mst = modeState(room)
  local players = {}
  for _, p in ipairs(room.players) do
    local ok, ps = pcall(playerSnap, room, p, mst)
    players[#players + 1] = ok and ps or { seat = p.seat, id = p.id, err = tostring(ps) }
  end
  return {
    draw_pile = #(room.draw_pile or {}),
    discard_pile = #(room.discard_pile or {}),
    processing = #(room.processing_area or {}) > 0 and cardList(room.processing_area) or nil,
    banners = next(room.banners or {}) and room.banners or nil,
    mode_state = mst,
    players = players,
  }
end

local function context(room)
  local cur = room.current
  return {
    round = room:getBanner("RoundCount") or 0,
    turn = turnCount(room),
    cur_seat = cur and cur.seat or nil,
    cur_id = cur and cur.id or nil,
    phase = cur and phaseName(cur.phase) or nil,
  }
end

---------------------------------------------------------------------------
-- 请求 / 回复的结构化
---------------------------------------------------------------------------

local req_fields = {
  AskForUseActiveSkill = { "skill", "prompt", "cancelable", "extra_data" },
  AskForUseCard = { "skill", "pattern", "prompt", "cancelable", "extra_data", "disabled_skills" },
  AskForResponseCard = { "skill", "pattern", "prompt", "cancelable", "extra_data", "disabled_skills" },
  AskForSkillInvoke = { "skill", "prompt" },
  AskForChoices = { "choices", "all_choices", "num", "cancelable", "skill", "prompt", "detailed", "single" },
  AskForCardChosen = { "target", "flag", "prompt", "skill" },
  AskForAG = { "ids", "cancelable", "reason" },
  AskForGeneral = { "generals", "n", "no_convert", "heg", "rule_type", "prompt", "extra_data" },
}

local function parseReq(cmd, data)
  local f = req_fields[cmd]
  if not f or type(data) ~= "table" then return nil end
  local ret = {}
  for i, k in ipairs(f) do ret[k] = data[i] end
  return ret
end

local card_reply_cmds = { AskForCardChosen = true, AskForAG = true }

local function parseReply(cmd, r, room)
  if r == nil then return nil end
  if r == "" or r == "__cancel" then return { cancel = true } end
  local tr = type(r)
  if cmd == "AskForSkillInvoke" then return { invoke = true } end
  if tr == "number" and card_reply_cmds[cmd] then return { cards = { cardInfo(r) } } end
  if tr ~= "table" then return nil end
  if r.card ~= nil then
    local ret = {}
    local c = r.card
    if type(c) == "number" then
      ret.card = cardInfo(c)
    elseif type(c) == "table" then
      ret.skill = c.skill
      ret.subcards = cardList(c.subcards)
    end
    if type(r.targets) == "table" then
      ret.targets = r.targets
      local seats = {}
      for i, pid in ipairs(r.targets) do
        local p = type(pid) == "number" and room:getPlayerById(pid)
        seats[i] = p and p.seat or nil
      end
      ret.target_seats = seats
    end
    ret.interaction = r.interaction_data
    ret.special_skill = r.special_skill
    return ret
  end
  if #r > 0 then
    if type(r[1]) == "string" then
      if cmd == "AskForGeneral" then return { generals = r } end
      return { choices = r }
    elseif type(r[1]) == "number" and math.type(r[1]) == "integer" and Fk:getCardById(r[1]) then
      return { cards = cardList(r) }
    end
  end
  return nil
end

---------------------------------------------------------------------------
-- 文件
---------------------------------------------------------------------------

local function isEnabled() -- 开关：M.force > 环境变量 FK_AI_LOG > 文件 ai_data.enable
  if M.force ~= nil then return M.force end
  local ok, v = pcall(raw_getenv, "FK_AI_LOG")
  if ok and v and v ~= "" then return v ~= "0" end
  local f = raw_open and raw_open("ai_data.enable", "r")
  if f then f:close() return true end
  return false
end

M.isEnabled = function() return isEnabled() end

local function mkdir(dir)
  if FileIO and FileIO.isDir and FileIO.isDir(dir) then return end
  if not raw_execute then return end
  if is_windows then
    raw_execute('mkdir "' .. dir:gsub("/", "\\") .. '" 2>nul')
  else
    raw_execute("mkdir -p '" .. dir .. "' 2>/dev/null")
  end
end

local function openFile(s)
  local date = os_date("%Y-%m-%d")
  local dir = ROOT_DIR .. "/" .. date
  local path = dir .. "/" .. s.gid .. ".jsonl"
  local fh = raw_open(path, "a")
  if not fh then
    mkdir(ROOT_DIR)
    mkdir(dir)
    fh = raw_open(path, "a")
  end
  if not fh then -- 建不了日期目录就退而写在 ai_data 根下
    path = ROOT_DIR .. "/" .. date .. "_" .. s.gid .. ".jsonl"
    fh = raw_open(path, "a")
  end
  s.path = path
  return fh
end

local function writeLine(s, line)
  if s.dead then return end
  if not s.fh then
    s.fh = openFile(s)
    if not s.fh then s.dead = true return end
  end
  s.fh:write(line, "\n")
  s.lines = s.lines + 1
  if s.lines % FLUSH_EVERY == 0 then s.fh:flush() end
end

local function getState(room)
  local s = states[room]
  if s ~= nil then return s end
  if not isEnabled() then states[room] = false return false end
  game_counter = game_counter + 1
  s = {
    gid = string.format("%s-r%s-%d-%s%04x", os_date("%Y%m%d-%H%M%S"), tostring(room.id or 0),
      game_counter, proc_tag, math.floor(os_clock() * 1000000) % 65536),
    seq = 0, lines = 0, buf = {}, started = false, ended = false,
    t0 = os_time(),
  }
  states[room] = s
  return s
end

local function emit(s, line)
  if s.started then writeLine(s, line) else s.buf[#s.buf + 1] = line end
end

---------------------------------------------------------------------------
-- 对外接口（全部 pcall）
---------------------------------------------------------------------------

local function doGameStart(room, s)
  if s.started or s.dead then return end
  s.started = true
  local settings = room.settings or {}
  local players = {}
  for _, p in ipairs(room.players) do
    players[#players + 1] = {
      seat = p.seat, id = p.id, role = p.role, general = p.general,
      deputy = (p.deputyGeneral ~= "" and p.deputyGeneral or nil), kingdom = p.kingdom,
      hp = p.hp, maxHp = p.maxHp, ctrl = ctrlKind(p),
    }
  end
  local line = toJson {
    t = "game_start", gid = s.gid, ts = os_time(), date = os_date("%Y-%m-%d %H:%M:%S"),
    logger_ver = M.VERSION, engine = fk.FK_VER,
    mode = room:getSettings("gameMode"), room_id = room.id, seed = room._rand_seed,
    settings = {
      generalNum = settings.generalNum, enableDeputy = settings.enableDeputy,
      luckTime = settings.luckTime, timeout = room.timeout,
      disabledPack = settings.disabledPack,
    },
    players = players,
    late = s.late or nil, -- true 表示不是在开局时写的（模式没走 GameLogic:action，或缓存满了）
    snap = snapshot(room),
  }
  writeLine(s, line)
  for _, l in ipairs(s.buf) do writeLine(s, l) end
  s.buf = {}
end

--- 开局（GameLogic:action 开头调用）：写 game_start 及之前缓存的决策（选将等）
function M.gameStart(room)
  pcall(function()
    local s = getState(room)
    if s then doGameStart(room, s) end
  end)
end

--- Request:ask 开始时调用。返回上下文（未开启时 nil）
---@param req Request
function M.beginRequest(req)
  local ok, ret = pcall(function()
    local room = req.room
    if not (room and room.logic and room.players) then return nil end
    local s = getState(room)
    if not s or s.dead or s.ended then return nil end
    local cmd = req.command
    if cmd == "EmptyRequest" or cmd == "GetPlayerHandcards" then return nil end
    local ctx = {
      s = s, room = room,
      ctx = context(room),
      snap_json = toJson(snapshot(room)),
      t0 = os.getms and os.getms() or nil,
      by = {}, think = {},
    }
    req._ailog = ctx
    return ctx
  end)
  return ok and ret or nil
end

--- 复制 _finish 规范化之前的原始回复
function M.copyResults(req)
  local ok, ret = pcall(table.simpleClone, req.result)
  return ok and ret or {}
end

--- Request:ask 结束时调用：每个实际作答（或超时）的角色写一行 decision
function M.endRequest(ctx, req, raw)
  pcall(function()
    local s, room = ctx.s, ctx.room
    if s.dead or s.ended then return end
    local cmd = req.command
    local overtime = {}
    for _, p in ipairs(req.overtimes or {}) do overtime[p.id] = true end
    local elapsed = ctx.t0 and os.getms and math.floor((os.getms() - ctx.t0) / 1000) or nil
    for _, p in ipairs(req.players) do
      local r = raw[p.id]
      if r ~= "__failed_in_race" then -- 抢答类询问里别人先答了、自己没轮到：不算决策
        s.seq = s.seq + 1
        local sp = p.serverplayer
        local controller = sp and sp:getId()
        local data = req.data[p.id]
        local final = req.result[p.id]
        local line = toJson {
          t = "decision", gid = s.gid, seq = s.seq, ts = os_time(),
          round = ctx.ctx.round, turn = ctx.ctx.turn, cur_seat = ctx.ctx.cur_seat, cur_id = ctx.ctx.cur_id,
          phase = ctx.ctx.phase,
          cmd = cmd, n_asked = #req.players,
          actor = {
            seat = p.seat, id = p.id, role = p.role, general = p.general,
            deputy = (p.deputyGeneral ~= "" and p.deputyGeneral or nil),
            ctrl = ctrlKind(p), controller = (controller ~= p.id) and controller or nil,
          },
          by = ctx.by[p.id],              -- "ai" | "human" | nil(没答)
          timeout = overtime[p.id] or false,
          defaulted = (r == nil or r == "__cancel") and final ~= "" or false, -- 用了默认回复
          think_ms = ctx.think[p.id] or elapsed,
          req = data,
          req_parsed = parseReq(cmd, data),
          reply_raw = (r ~= final) and r or nil, -- 与 reply 相同时省略
          reply = final,
          reply_parsed = parseReply(cmd, final, room),
        }
        -- 局面快照每个请求只编码一次，拼接到行尾；与本局上一份快照完全相同时只写引用
        if s.last_snap == ctx.snap_json then
          line = line:sub(1, -2) .. ',"snap_same_as":' .. s.last_snap_seq .. "}"
        else
          line = line:sub(1, -2) .. ',"snap":' .. ctx.snap_json .. "}"
          s.last_snap, s.last_snap_seq = ctx.snap_json, s.seq
        end
        if not s.started and #s.buf >= PRESTART_MAX then s.late = true doGameStart(room, s) end
        emit(s, line)
      end
    end
  end)
end

--- Room:gameOver 里调用：写 game_end 并关文件
---@param winners string @ 获胜者 id 用 + 连接；"" 为平局
function M.gameEnd(room, winners)
  pcall(function()
    local s = states[room]
    if not s or s.ended or s.dead then return end
    if not s.started then
      if s.seq == 0 then s.ended = true return end -- 一个决策都没有：不建文件
      s.late = true
      doGameStart(room, s)
    end
    s.ended = true
    local win_ids, win_roles = {}, {}
    for _, id in ipairs((winners or ""):split("+")) do
      local p = tonumber(id) and room:getPlayerById(tonumber(id))
      if p then
        win_ids[#win_ids + 1] = p.id
        if not table.contains(win_roles, p.role) then win_roles[#win_roles + 1] = p.role end
      end
    end
    local summary = room:getBanner("GameSummary") or {}
    local initial = {}
    for _, info in ipairs(room:getBanner("InitialGeneral") or {}) do initial[info[1]] = info end
    local players = {}
    for _, p in ipairs(room.players) do
      local sm = summary[p.seat] or {}
      local ig = initial[p.id]
      players[#players + 1] = {
        seat = p.seat, id = p.id, role = p.role, general = p.general,
        deputy = (p.deputyGeneral ~= "" and p.deputyGeneral or nil),
        initial_general = ig and ig[2] or nil,
        alive = not p.dead, hp = p.hp, maxHp = p.maxHp, ctrl = ctrlKind(p),
        result = sm.win, kills = sm.kill, kill_list = sm.killList,
        damage = sm.damage, damaged = sm.damaged, recover = sm.recover, turns = sm.turn, draw = sm.draw,
      }
    end
    writeLine(s, toJson {
      t = "game_end", gid = s.gid, ts = os_time(),
      mode = room:getSettings("gameMode"),
      winners = win_ids, win_roles = win_roles, draw = (winners == "" or #win_ids == 0),
      rounds = room:getBanner("RoundCount") or 0, turns = turnCount(room),
      decisions = s.seq, duration_s = os_time() - s.t0,
      mode_state = modeState(room),
      players = players,
    })
    if s.fh then s.fh:close() s.fh = nil end
  end)
end

--- 当前房间的日志文件路径（测试用）
function M.pathOf(room)
  local s = states[room]
  return s and s.path or nil
end

return M
