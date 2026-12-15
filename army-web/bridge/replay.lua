-- Public 4v4 replay recorder. Loaded inside luarun.py by export.lua and test.lua.
-- It only observes broadcasts of a room; engine files and rules stay untouched.

-- The robot AI depends on pairs() order, which Lua randomizes per process. Iterate in a
-- sorted order in this VM only. Must be installed before the engine is loaded.
local function rank(k)
  if type(k) == "number" then return 1, k end
  if type(k) == "string" then return 2, k end
  local name = type(k) == "table" and (rawget(k, "id") or rawget(k, "name"))
  return 3, tostring(name or type(k))
end

function pairs(t)
  local mt = getmetatable(t)
  if type(mt) == "table" and mt.__pairs then return mt.__pairs(t) end
  local keys, i = {}, 0
  for k in next, t do keys[#keys + 1] = k end
  table.sort(keys, function(a, b)
    local ra, va = rank(a)
    local rb, vb = rank(b)
    if ra ~= rb then return ra < rb end
    return va < vb
  end)
  return function()
    while true do
      i = i + 1
      local k = keys[i]
      if k == nil then return nil end
      local v = t[k]
      if v ~= nil then return k, v end -- skip entries removed during the traversal
    end
  end, t, nil
end

local H = dofile "packages/sgs4v4/test/harness.lua"
local M = { H = H, io = fk.io }

-- Field allowlist. Nothing outside this table is ever written.
local FIELDS = {
  card = { "source", "card", "targets" },
  response = { "seat", "card" },
  health = { "seat", "hp", "maxHp" },
  status = { "seat", "state" },
  replacement = { "seat", "hp", "maxHp" },
  ["end"] = {},
}

local function object(t, fields)
  local out = {}
  for i, k in ipairs(fields) do
    out[i] = json.encode(k) .. ":" .. json.encode(assert(t[k], "missing field " .. k))
  end
  return "{" .. table.concat(out, ",") .. "}"
end

--- Serialize with a fixed key order, one record per line.
local function encode(rec)
  local seats, events = {}, {}
  for i, s in ipairs(rec.seats) do seats[i] = object(s, { "seat", "hp", "maxHp" }) end
  for i, e in ipairs(rec.events) do
    events[i] = object(e, { "seq", "type", table.unpack(FIELDS[e.type]) })
  end
  return '{"version":1,"seats":[\n' .. table.concat(seats, ",\n") ..
    '\n],"events":[\n' .. table.concat(events, ",\n") .. "\n]}\n"
end

--- Start observing `room`. Recording begins at the public $GameStart log, when the seats are
--- final and every general's hp has been broadcast.
function M.attach(room)
  local rec = { seats = {}, events = {}, encode = encode }
  local seatOf = {}  -- player id -> opening seat; summoned units are never added
  local pub = {}     -- player id -> last broadcast hp / maxHp
  local flags = {}   -- seat -> { quota, swapping, revived }
  local started, ended = false, false

  local function emit(type, e)
    e.type, e.seq = type, #rec.events + 1
    rec.events[e.seq] = e
  end

  local function start()
    started = true
    for i, p in ipairs(room.players) do
      seatOf[p.id], flags[i] = i, {}
      rec.seats[i] = { seat = i, hp = pub[p.id].hp, maxHp = pub[p.id].maxHp }
    end
  end

  local logs = {}
  local function onCard(seat, log)
    local targets = {}
    for _, id in ipairs(log.to or {}) do targets[#targets + 1] = seatOf[id] end
    emit("card", { source = seat, card = log.card[1].name, targets = targets })
  end
  local function onResponse(seat, log) emit("response", { seat = seat, card = log.card[1].name }) end
  local function onOut(seat) emit("status", { seat = seat, state = "eliminated" }) end
  logs["#UseCard"], logs["#UseCardToTargets"] = onCard, onCard
  logs["#UseCardToCard"], logs["#ResponsePlayCard"] = onResponse, onResponse
  logs["#Sgs4v4Out"], logs["#Sgs4v4OutNoQuota"] = onOut, onOut
  logs["#Sgs4v4QuotaUsed"] = function(seat) flags[seat].quota = true end -- sent before "dead"
  logs["#Sgs4v4Swap"] = function(seat) flags[seat].swapping = true end

  local notify, property = room.doBroadcastNotify, room.broadcastProperty

  function room.doBroadcastNotify(self, command, data, players)
    -- A message with an explicit recipient list may be private: ignore it.
    if not ended and (players == nil or players == self.players) then
      if command == "GameLog" then
        if data.type == "$GameStart" and not started then start() end
        local seat = started and seatOf[data.from]
        if seat and logs[data.type] then logs[data.type](seat, data) end
      elseif command == "GameOver" and started then
        ended = true
        emit("end", {})
      end
    end
    return notify(self, command, data, players)
  end

  function room.broadcastProperty(self, player, key)
    local id = player.id
    local seat = seatOf[id]
    if key == "hp" or key == "maxHp" then
      pub[id] = pub[id] or {}
      local old = pub[id][key]
      pub[id][key] = player[key]
      local f = flags[seat]
      if f and not ended then
        local e = { seat = seat, hp = pub[id].hp, maxHp = pub[id].maxHp }
        if f.revived and key == "hp" then
          flags[seat] = {}
          emit("replacement", e)
        elseif not f.swapping and old ~= player[key] then
          emit("health", e)
        end
      end
    elseif key == "dead" and seat and not ended then
      local f = flags[seat]
      if player.dead then
        emit("status", { seat = seat, state = "dead" })
        if f.quota then emit("status", { seat = seat, state = "waiting" }) end
      elseif f.swapping then
        f.revived = true -- the full-hp broadcast that follows completes the arrival
      else
        flags[seat] = {}
        emit("status", { seat = seat, state = "active" })
      end
    end
    return property(self, player, key)
  end

  return rec
end

--- Play one full AI game. Returns the JSON text and the finished room.
function M.play(seed)
  math.randomseed(seed) -- the robot AI also draws from the global generator
  local rec
  local room, info = H.newRoom{ ai = true, seed = seed, before_start = function(r) rec = M.attach(r) end }
  H.runToEnd(room)
  H.close(room)
  -- A crashed room also ends through gameOver(""); never export that as a game.
  assert(info.winners ~= "" or #H.logsOfType(info, "#NoCardDraw") > 0, "game aborted, see the log above")
  return rec:encode(), room
end

return M
