-- Run from army-web/:
--   python -B ../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py bridge/test.lua [extra seeds...]
local DIR = debug.getinfo(1, "S").source:match("^@(.*[/\\])")
local R = dofile(DIR .. "replay.lua")
local H = R.H
local check = H.check

-- Independent copy of the CLAUDE.md contract: do not derive it from replay.lua.
local FIELDS = {
  card = "card,seq,source,targets,type", response = "card,seat,seq,type",
  health = "hp,maxHp,seat,seq,type", status = "seat,seq,state,type",
  replacement = "hp,maxHp,seat,seq,type", ["end"] = "seq,type",
}
local STATES = { active = true, dead = true, waiting = true, eliminated = true }

local function keys(t)
  local ks = {}
  for k in pairs(t) do ks[#ks + 1] = tostring(k) end
  table.sort(ks)
  return table.concat(ks, ",")
end

local function isSeat(n) return math.type(n) == "integer" and n >= 1 and n <= 8 end

local function read(name)
  local f = assert(R.io.open(DIR .. name, "rb"))
  local s = f:read("a")
  f:close()
  return s
end

--- Validate a JSON text against the contract; returns the decoded replay.
local function validate(text, label)
  local r = json.decode(text)
  check(keys(r) == "events,seats,version" and r.version == 1 and #r.seats == 8, "%s root", label)
  for i, s in ipairs(r.seats) do
    check(keys(s) == "hp,maxHp,seat" and s.seat == i, "%s seat record %d", label, i)
  end
  for i, e in ipairs(r.events) do
    check(e.seq == i, "%s seq %d", label, i)
    check(FIELDS[e.type] == keys(e), "%s event %d fields: %s", label, i, keys(e))
    check((e.type == "end") == (i == #r.events), "%s end is last and only last", label)
    if e.type == "card" then
      check(isSeat(e.source) and type(e.card) == "string", "%s card %d", label, i)
      for _, t in ipairs(e.targets) do check(isSeat(t), "%s target %d", label, i) end
    elseif e.type ~= "end" then
      check(isSeat(e.seat), "%s seat %d", label, i)
      check(e.type ~= "status" or STATES[e.state], "%s state %d", label, i)
    end
  end
  return r
end

--- Replay the events only, then compare with the server's own final players.
local function compareFinal(r, players, label)
  local view = {}
  for i, s in ipairs(r.seats) do view[i] = { hp = s.hp, maxHp = s.maxHp, down = false } end
  for _, e in ipairs(r.events) do
    local v = view[e.seat]
    if e.type == "health" or e.type == "replacement" then v.hp, v.maxHp = e.hp, e.maxHp end
    if e.type == "replacement" then v.down = false end
    if e.type == "status" then v.down = e.state ~= "active" end
  end
  for i, v in ipairs(view) do
    local p = players[i]
    check(v.hp == p.hp and v.maxHp == p.maxHp and v.down == p.dead,
      "%s final seat %d: replay %d/%d server %d/%d", label, i, v.hp, v.maxHp, p.hp, p.maxHp)
  end
end

--- Short trace for order assertions, e.g. "card:1:savage_assault".
local function trace(r, from)
  local out = {}
  for i = from or 1, #r.events do
    local e = r.events[i]
    out[#out + 1] = table.concat({ e.type, e.source or e.seat or "", e.card or e.state or e.hp or "" }, ":")
  end
  return table.concat(out, " ")
end

------------------------------------------------------------------------
print("--- synthetic notifications: hidden fields are filtered out")
do
  local players = {}
  for i = 1, 8 do players[i] = { id = 100 + i, hp = 4, maxHp = 4, dead = false, role = "SECRET" } end
  local room = { players = players, doBroadcastNotify = function() end, broadcastProperty = function() end }
  local rec = R.attach(room)
  local function set(i, k, v) players[i][k] = v; room:broadcastProperty(players[i], k) end
  local function log(t, only) t.SECRET = "SECRET"; room:doBroadcastNotify("GameLog", t, only) end
  for i = 1, 8 do set(i, "maxHp", 4); set(i, "hp", 4) end
  log{ type = "$GameStart" }
  players[1].seat = 5 -- later renumbering must not move the fixed seat
  local slash = { name = "slash", id = 77, SECRET = "SECRET" }
  log{ type = "#UseCardToTargets", from = 101, to = { 103, 102, 999 }, card = { slash } }
  log{ type = "#UseCard", from = 102, card = { { name = "analeptic" } } }
  log{ type = "#UseCardToCard", from = 103, card = { { name = "jink" } }, arg = slash }
  log{ type = "#ResponsePlayCard", from = 104, card = { slash } }
  -- private or unrelated traffic
  log({ type = "#UseCard", from = 105, card = { { name = "SECRET" } } }, { players[5] })
  log{ type = "#UseCard", from = 999, card = { { name = "SECRET" } } }
  log{ type = "#Sgs4v4RevealRole", from = 105, arg = "SECRET" }
  set(5, "role", "SECRET")
  set(5, "general", "SECRET")
  room:doBroadcastNotify("SetPlayerMark", { 105, "@[sgs4v4_general]sgs4v4_backup", "SECRET" })
  room:doBroadcastNotify("LogEvent", { type = "Damage", to = 102, damageNum = 5 })
  -- dead -> waiting -> replacement; the health reset inside the swap is not an event
  set(2, "hp", -1)
  log{ type = "#Sgs4v4QuotaUsed", from = 102, arg = "SECRET" }
  set(2, "dead", true)
  log{ type = "#Sgs4v4Swap", from = 102, arg = "SECRET", arg2 = "SECRET" }
  set(2, "maxHp", 3); set(2, "hp", 3); set(2, "dead", false); set(2, "hp", 3)
  -- out of the game, then an ordinary revival
  set(3, "hp", 0); set(3, "dead", true)
  log{ type = "#Sgs4v4Out", from = 103 }
  set(3, "dead", false); set(3, "hp", 4)
  room:doBroadcastNotify("GameOver", "SECRET")
  set(4, "hp", 1)
  local text = rec:encode()
  check(not text:find("SECRET", 1, true), "no hidden value in the output")
  check(text == read("synthetic.json"), "output equals synthetic.json, got:\n%s", text)
  validate(text, "synthetic")
end

------------------------------------------------------------------------
print("--- scripted engine room: group card order, swap, elimination, end")
do
  local reply, rec = {}, nil
  local room = H.newRoom{ scripted = true, seed = 11,
    before_start = function(room) rec = R.attach(room) end,
    reply_fn = function(id, command)
      local r = reply[id]
      if r and command == "AskForResponseCard" then reply[id] = nil; return r end
    end }
  local P = room.players
  -- Strip every skill so that only the cards and the mode rules act.
  H.run(room, function()
    for _, p in ipairs(P) do
      local lose = {}
      for _, s in ipairs(Fk.generals[p.general]:getSkillNameList(true)) do
        if p:hasSkill(s, true, true) then lose[#lose + 1] = "-" .. s end
      end
      if #lose > 0 then room:handleAddLoseSkills(p, table.concat(lose, "|"), nil, false, true) end
    end
  end)
  for _, case in ipairs{ { "savage_assault", "slash" }, { "archery_attack", "jink" } } do
    local start = #rec.events + 1
    H.run(room, function()
      for _, i in ipairs{ 3, 6 } do
        local card = room:printCard(case[2])
        room:obtainCard(P[i], card, true)
        reply[P[i].id] = { card = card.id, targets = {} }
      end
      room:useCard{ from = P[1], card = Fk:cloneCard(case[1]), tos = {} }
    end)
    local want = { "card:1:" .. case[1] }
    for i = 2, 8 do
      want[#want + 1] = (i == 3 or i == 6) and ("response:%d:%s"):format(i, case[2]) or ("health:%d:%d"):format(i, P[i].hp)
    end
    local got = trace({ events = rec.events }, start)
    check(got == table.concat(want, " "), "%s order: %s", case[1], got)
    check(table.concat(rec.events[start].targets, ",") == "2,3,4,5,6,7,8", "%s targets", case[1])
  end

  local victim = H.byRole(room, "loyalist")[1]
  local seat, foe = victim.seat, H.byRole(room, "renegade")[1]
  local function kill(v)
    local start = #rec.events + 1
    H.run(room, function() room:damage{ from = foe, to = v, damage = v.hp } end)
    return trace({ events = rec.events }, start)
  end
  local got = kill(victim)
  check(got == ("health:%d:0 status:%d:dead status:%d:waiting replacement:%d:%d"):format(seat, seat, seat, seat, victim.hp),
    "swap: %s", got)
  got = kill(victim)
  check(got:find(("^health:%d:%%-?%%d+ status:%d:dead status:%d:eliminated$"):format(seat, seat, seat)), "out: %s", got)
  H.run(room, function() room:gameOver("renegade+rebel") end)
  compareFinal(validate(rec:encode(), "scripted"), P, "scripted")
  H.close(room)
end

------------------------------------------------------------------------
print("--- seed 1 AI game: reproducible, equal to sample.json, final state matches the server")
do
  local text, room = R.play(1)
  check(text == read("sample.json"), "seed 1 reproduces sample.json byte for byte")
  local r = validate(text, "sample")
  compareFinal(r, room.players, "sample")
  local n = {}
  for _, e in ipairs(r.events) do
    local k = e.state and e.type .. "/" .. e.state or e.type
    n[k] = (n[k] or 0) + 1
    if e.card == "savage_assault" or e.card == "archery_attack" then n[e.card] = (n[e.card] or 0) + 1 end
  end
  for k, v in pairs(n) do H.printf("  coverage %-18s %d", k, v) end
end
for _, arg in ipairs(__args) do
  local seed = assert(math.tointeger(tonumber(arg)), "extra seeds must be integers")
  local text, room = R.play(seed)
  compareFinal(validate(text, "seed " .. seed), room.players, "seed " .. seed)
  local _, revived = text:gsub('"state":"active"', "")
  local _, archery = text:gsub('"archery_attack"', "")
  local _, negative = text:gsub('"hp":%-', "")
  local _, swaps = text:gsub('"replacement"', "")
  H.printf("seed %d: swaps %d, archery_attack %d, negative hp %d, revivals %d", seed, swaps, archery, negative, revived)
end
return H.finish("bridge")
