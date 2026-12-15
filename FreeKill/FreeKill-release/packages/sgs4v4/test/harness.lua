-- SPDX-License-Identifier: GPL-3.0-or-later
-- Shared helpers for the engine-level tests of sgs4v4.
-- Builds real Room objects (engine Lua, engine AI, engine fake C++ backend)
-- running sgs4v4_mode, and instruments them so tests can assert on what
-- actually happened.

dofile "packages/sgs4v4/test/boot.lua"

local U = require "packages.sgs4v4.rule_util"
local C = require "packages.sgs4v4.core"

local H = { U = U, C = C, fails = 0, checks = 0 }

function H.printf(fmt, ...) print(string.format(fmt, ...)) end

function H.check(cond, fmt, ...)
  H.checks = H.checks + 1
  if not cond then
    H.fails = H.fails + 1
    print("  FAIL: " .. string.format(fmt, ...))
  end
  return cond
end

-- Grab the fake C++ room the engine's fake backend created.
FkTest.initRoom()
local cRoom = FkTest.room.room
FkTest.clearRoom()
H.cRoom = cRoom

-- SGS4V4_TEST_ALL=1 plays with every installed general pack; by default the
-- scripted checks use only the base game, whose generals they were written for.
local base_only = (fk.os or os).getenv("SGS4V4_TEST_ALL") ~= "1"
local function disabled_list()
  local ret = {}
  if not base_only then return ret end
  local keep = { standard = true, standard_cards = true, maneuvering = true }
  -- SGS4V4_TEST_EXTRA=name adds one more general pack to the base game.
  local extra = (fk.os or os).getenv("SGS4V4_TEST_EXTRA")
  if extra then keep[extra] = true end
  for _, name in ipairs(Fk.package_names) do
    if not keep[name] then table.insert(ret, name) end
  end
  return ret
end
local settings = {
  enableFreeAssign = false, enableDeputy = false,
  gameMode = "sgs4v4_mode",
  disabledPack = disabled_list(), disabledGenerals = {},
  generalNum = 3, generalTimeout = 15, luckTime = 0, password = "",
}

--- Tell the fake client (player id 1) that it sits in a fresh sgs4v4 room.
local function resetClient()
  ClientInstance:initialize(ClientInstance.client)
  Self = ClientPlayer:new(ClientInstance.client:getSelf())
  ClientSelf = Self
  ClientInstance.players = { Self }
  ClientInstance.alive_players = { Self }
  local sp = cRoom:getOwner()
  sp:doNotify("EnterRoom", cbor.encode { 8, 15, settings })
  local plist = cRoom:getPlayers()
  for i = 1, 7 do
    local p = plist:at(i)
    sp:doNotify("AddPlayer", cbor.encode { p:getId(), p:getScreenName(), p:getAvatar(), true, 0 })
  end
  -- EnterRoom builds a fresh ClientInstance/Self, so the ClientSelf set above is stale (its .next is nil);
  -- doRequest swaps Self = ClientSelf for every request, and a stale Self crashes distanceTo and then loops
  -- forever on "cannot resume dead coroutine" (one such game grew to 20 GB). Point it at the live player.
  ClientSelf = ClientInstance:getPlayerById(ClientSelf.id) or Self
end

--- Records of what happened in the current room.
H.rec = nil

local orig_onDeathDecide, orig_doSwap = C.onDeathDecide, C.doSwap

--- Independent head count: alive players plus those with a decided swap.
local function countTeams(room)
  local st = C.getState(room)
  local a, b = 0, 0
  for _, p in ipairs(room.players) do
    if (not p.dead or st.pending[p.id]) and not C.isUnit(p) then -- summoned units are not team members
      if p.role == "lord" or p.role == "loyalist" then a = a + 1 else b = b + 1 end
    end
  end
  return a, b
end
H.countTeams = countTeams

C.onDeathDecide = function(room, victim, killer)
  local rec = H.rec
  local st = C.getState(room)
  local team = C.teamOf(victim)
  local quota_before = st.quota[team]
  local had_backup = st.backup[victim.id]
  orig_onDeathDecide(room, victim, killer)
  -- a summoned unit (tujian) is not a player: it has no backup, and a dead unit may be
  -- summoned again later, so it is not recorded as a death of the 4v4 rules
  if C.isUnit(victim) then return end
  local d = {
    victim = victim, killer = killer, team = team,
    general = victim.general, role = victim.role,
    will_swap = st.pending[victim.id] == true,
    quota_before = quota_before, quota_after = st.quota[team],
    had_backup = had_backup,
  }
  table.insert(rec.deaths, d)
  H.check(victim.role_shown == true, "victim role revealed")
  if killer and killer ~= victim then
    H.check(killer.role_shown == true, "killer role revealed")
  end
  H.check(d.will_swap == (had_backup ~= nil and quota_before > 0), "swap decided iff backup and quota")
  H.check(d.quota_after == quota_before - (d.will_swap and 1 or 0), "quota decrement")
  H.check(d.quota_after >= 0, "quota never negative")
end

-- The state the rules guarantee is checked right after the 4 cards are dealt and BEFORE
-- C.debut runs the incoming general's "游戏开始时/登场" skills: those (and other players'
-- reactions to them) may legally change hp, hand, equips, skills or even the general.
local orig_debut = C.debut
local swap_snap = nil -- { player, old, expected } while a swap of that player is in progress

local function checkArrival(room, player, old, expected)
  local st = C.getState(room)
  H.check(not player.dead, "swapped player is alive")
  H.check(table.contains(room.alive_players, player), "swapped player in alive_players")
  H.check(player.general == expected and expected ~= old, "general is the backup (%s)", tostring(expected))
  local g = Fk.generals[player.general]
  local want_max = g.maxHp + ((player.role == "lord" or player.role == "renegade") and 1 or 0) -- both leaders +1
  H.check(player.maxHp == want_max and player.hp == want_max, "full hp %d/%d want %d (%s)",
    player.hp, player.maxHp, want_max, player.general)
  -- ">=": an "initial hand" modifier of the incoming general may deal more than the standard number
  -- 起始手牌数可被技能修改（乐周瑜顾音：自己 0 张、别人 +1），按 core 实际分配的张数检查
  local want = player._sgs4v4_swap_dealt or U.config.swap_draw_num
  H.check(#player:getCardIds("h") >= want, "new general has at least %d cards (has %d)",
    want, #player:getCardIds("h"))
  H.check(st.backup[player.id] == nil and not st.pending[player.id], "backup consumed")
  for _, sname in ipairs(Fk.generals[old]:getSkillNameList(true)) do
    if not table.contains(g:getSkillNameList(true), sname) then
      H.check(not player:hasSkill(sname, true, true), "old skill %s removed", sname)
    end
  end
  for _, sname in ipairs(g:getSkillNameList(false)) do
    -- a faction skill (attached_kingdom) is only present for a matching kingdom
    local ak = Fk.skills[sname] and Fk.skills[sname]:getSkeleton().attached_kingdom or {}
    if #ak == 0 or table.contains(ak, player.kingdom) then
      H.check(player:hasSkill(sname, true, true), "new skill %s present", sname)
    end
  end
end

C.debut = function(room, player)
  local snap = swap_snap
  if snap and snap.player == player then
    swap_snap = nil
    snap.checked = true
    if not room.game_finished then checkArrival(room, player, snap.old, snap.expected) end
  end
  return orig_debut(room, player)
end

C.doSwap = function(room, player)
  local rec = H.rec
  local st = C.getState(room)
  local was_pending = st.pending[player.id]
  local expected = st.backup[player.id]
  local old = player.general
  local in_own_turn = room.current == player and player.phase ~= Player.NotActive
  local snap = was_pending and { player = player, old = old, expected = expected } or nil
  swap_snap = snap
  orig_doSwap(room, player)
  if swap_snap == snap then swap_snap = nil end
  if was_pending and not room.game_finished then
    local s = { player = player, old = old, new = expected, in_own_turn = in_own_turn }
    table.insert(rec.swaps, s)
    -- arrival state was checked just before the debut skills; if debut was skipped, check it now
    if not snap.checked then checkArrival(room, player, old, expected) end
    -- After debut only what nothing may undo (a debut skill could even cost the player his life).
    H.check(st.backup[player.id] == nil and not st.pending[player.id], "backup consumed")
    -- Not a failure: "game start" skills also fire on arrival (user ruling), so the incoming
    -- general may legitimately put cards into its own equip / judge area. Print it for the record.
    if #player:getCardIds("ej") > 0 then
      H.printf("  note: %s arrives with %s", player.general, table.concat(table.map(player:getCardIds("ej"), function(id)
        local v = player:getVirtualEquip(id)
        return Fk:getCardById(id).name .. (v and ("<" .. v.name .. ">") or "")
      end), ","))
    end
    H.check(player.seat == table.indexOf(room.players, player), "seat unchanged")
    local seats = table.map(room.alive_players, function(p) return p.seat end)
    for i = 2, #seats do H.check(seats[i - 1] < seats[i], "alive_players in seat order") end
  end
end

--- Create a room running sgs4v4_mode.
---@param opts { ai: boolean?, scripted: boolean?, seed: integer?, reply_fn: function?, before_start: function? }
---  ai       all 8 players are AI-controlled ("trust" state) -> full games
---  scripted the game stops after setup; drive it with H.run(room, fn)
function H.newRoom(opts)
  opts = opts or {}
  cRoom._settings = cbor.encode(settings)
  for _, p in ipairs(cRoom.players) do
    p:setState(opts.ai and fk.Player_Trust or fk.Player_Online)
    p:setDied(false)
    p._fake_router = p._fake_router and p._fake_router._ui and p._fake_router or nil
  end
  resetClient()

  local mode = Fk.game_modes["sgs4v4_mode"]
  if not H._orig_logic then H._orig_logic = mode.logic end
  if opts.scripted then
    mode.logic = function()
      local l = H._orig_logic()
      function l:action()
        self:trigger(fk.GamePrepared)
        GameEvent.DrawInitial:create(DrawInitialData:new({ who = self.room.players })):exec()
        while true do
          local fn = coroutine.yield("__handleRequest")
          if type(fn) == "function" then fn() end
        end
      end
      return l
    end
  else
    mode.logic = H._orig_logic
  end

  local room = Room:new(cRoom)
  room._test_disable_delay = true
  if opts.seed then
    room._rand_seed = opts.seed
    room._rng = fk.rand(opts.seed)
  end

  local rec = { logs = {}, deaths = {}, swaps = {}, draws = {}, requests = {}, winners = nil }
  H.rec = rec
  room.sendLog = function(self, log)
    table.insert(rec.logs, log)
    return Room.sendLog(self, log)
  end
  room.drawCards = function(self, player, num, skillName, ...)
    table.insert(rec.draws, { player = player, num = num, reason = skillName })
    return Room.drawCards(self, player, num, skillName, ...)
  end
  room.gameOver = function(self, winners)
    if rec.winners == nil then rec.winners = winners end
    return Room.gameOver(self, winners)
  end
  -- capture every request (command + per-player data)
  rec.unhook = (function()
    local orig_ask = Request.ask
    Request.ask = function(req)
      if req.room == room and not req._asked then
        table.insert(rec.requests, { command = req.command, data = req.data,
          players = table.simpleClone(req.players) })
      end
      return orig_ask(req)
    end
    return function() Request.ask = orig_ask end
  end)()

  -- scripted human replies: opts.reply_fn(player_id, command, request_data)
  for _, p in ipairs(cRoom.players) do
    p.waitForReply = function(self)
      local req = room.current_request
      if opts.reply_fn and req then
        local r = opts.reply_fn(self:getId(), req.command, req.data[self:getId()])
        if r ~= nil then return cbor.encode(r) end
      end
      return "__cancel"
    end
  end

  -- spare fake robots, so that skills which add a unit to the table (Room:addNpc) work headless
  for i = 1, 4 do table.insert(room.unused_bots, FkTest.createFakePlayer(-900 - i)) end
  if opts.before_start then opts.before_start(room, rec) end

  -- First resume: with AI players and delays disabled this may already run
  -- the whole game; scripted rooms stop after the setup.
  RoomInstance = room
  room:resume("request_timer")
  RoomInstance = nil
  return room, rec
end

--- Run the room until the game is over (AI games).
function H.runToEnd(room, max_resumes)
  RoomInstance = room
  local n = 0
  -- A crashed room coroutine makes every further resume log an error; give
  -- up on the game after a handful of new errors instead of looping.
  local crit0 = #HostLog.criticals
  while not room.game_finished and n < (max_resumes or 100000) do
    n = n + 1
    if room:resume("request_timer") then break end
    if #HostLog.criticals - crit0 > 30 then
      print("ABORTED GAME: too many errors")
      break
    end
  end
  RoomInstance = nil
  return n
end

--- Run fn inside the room's main coroutine (scripted rooms only).
function H.run(room, fn)
  RoomInstance = room
  room:resume(fn)
  RoomInstance = nil
end

function H.close(room)
  if not room.game_finished then
    RoomInstance = room
    Pcall(room.gameOver, room, "")
    RoomInstance = nil
  end
  if H.rec and H.rec.unhook then H.rec.unhook() end
end

function H.logsOfType(rec, tp)
  return table.filter(rec.logs, function(l) return l.type == tp end)
end

function H.byRole(room, role)
  return table.filter(room.players, function(p) return p.role == role end)
end

function H.finish(name)
  -- Engine criticals are only failures of this package when it is involved.
  -- The bundled robot AI has bugs of its own (the engine catches them and
  -- falls back to the default reply); those are listed but not counted.
  local ours, foreign = 0, {}
  for _, msg in ipairs(HostLog.criticals) do
    msg = tostring(msg)
    if msg:find("sgs4v4", 1, true) then
      ours = ours + 1
    elseif not msg:find("^stack traceback") then
      local first = msg:match("^[^\n]*")
      foreign[first] = (foreign[first] or 0) + 1
    end
  end
  for first, n in pairs(foreign) do
    H.printf("engine critical outside this package x%d: %s", n, first)
  end
  local ok = H.fails == 0 and ours == 0
  H.printf("%s: %s (%d checks, %d failures, %d criticals involving sgs4v4, %d warnings)", name,
    ok and "PASSED" or "FAILED", H.checks, H.fails, ours, #HostLog.warnings)
  return ok
end

return H
