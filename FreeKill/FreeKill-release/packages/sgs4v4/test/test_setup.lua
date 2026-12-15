-- SPDX-License-Identifier: GPL-3.0-or-later
-- Setup phase of real rooms: package/mode registration, role deal, seat 1,
-- role visibility (server and client side), two-general pick.
--   python packages/sgs4v4/test/luarun.py packages/sgs4v4/test/test_setup.lua [rooms]
local H = dofile "packages/sgs4v4/test/harness.lua"
local U, C, check, printf = H.U, H.C, H.check, H.printf
local N = tonumber(__args[1]) or 300
-- With an extra general pack (SGS4V4_TEST_EXTRA=tujian) game-start skills may already have
-- changed the opening hand, and some generals bring extra choices (e.g. kingdom) during the pick.
local EXTRA = (fk.os or __os or os).getenv("SGS4V4_TEST_EXTRA")
local hand_modified = 0

-- package / mode registration
local mode = Fk.game_modes["sgs4v4_mode"]
check(Fk.packages["sgs4v4"] ~= nil, "package installed")
check(mode ~= nil and mode.minPlayer == 8 and mode.maxPlayer == 8, "mode registered for exactly 8")
check(Fk.skills["sgs4v4_rule"] ~= nil, "rule skill registered")
check(Fk:translate("sgs4v4_mode", "zh_CN") == "4v4 身份战", "display name")
check(table.contains(Fk.main_mode_list["role_mode"], "sgs4v4_mode"), "member of role_mode family")
check(mode:feasible({ playerNum = 8 }) and not mode:feasible({ playerNum = 7 }), "only 8 players feasible")
printf("generals usable on this install: %d, lord generals: %s",
  (function()
    local n = 0
    for _, g in pairs(Fk.generals) do if not g.hidden and not g.total_hidden then n = n + 1 end end
    return n
  end)(), table.concat(Fk.lords, ","))

local first_seat_hist, lord_seat_hist, lord_first = {}, {}, 0
local per_seen = {}
for i = 1, N do
  local room, rec = H.newRoom{ scripted = true, seed = 1000 + i }
  local st = C.getState(room)
  check(room.game_started and not room.game_finished, "room %d started", i)

  -- roles
  local roles = table.map(room.players, function(p) return p.role end)
  local cnt = {}
  for _, r in ipairs(roles) do cnt[r] = (cnt[r] or 0) + 1 end
  check(cnt.lord == 1 and cnt.loyalist == 3 and cnt.renegade == 1 and cnt.rebel == 3, "role multiset")
  check(not U.hasTeamBlock(roles), "room %d: no team in 4 consecutive seats (%s)", i, table.concat(roles, ","))
  for s, p in ipairs(room.players) do
    check(p.seat == s and p.next == room.players[s % 8 + 1], "seat/next chain")
    check((p.role_shown or false) == (p.role == "lord" or p.role == "renegade"), "only the two leaders (lord, renegade) are public (server)")
    if p.role == "lord" then lord_seat_hist[s] = (lord_seat_hist[s] or 0) + 1 end
  end
  if room.players[1].role == "lord" then lord_first = lord_first + 1 end
  first_seat_hist[room.players[1].id] = (first_seat_hist[room.players[1].id] or 0) + 1

  -- client side view of player 1
  for _, cp in ipairs(ClientInstance.players) do
    local sp = room:getPlayerById(cp.id)
    check(cp.seat == sp.seat, "client seat matches")
    check((cp.role_shown or false) == (sp.role == "lord" or sp.role == "renegade"), "only the two leaders are public (client)")
    if cp.id ~= Self.id then -- (own role is always visible to oneself)
      check((Self:roleVisible(cp) or false) == (sp.role == "lord" or sp.role == "renegade"), "client role visibility")
    end
  end
  check(ClientInstance:getBanner("@sgs4v4_quota_a") == "2" and ClientInstance:getBanner("@sgs4v4_quota_b") == "2",
    "quota banners on client")

  -- generals: the two leaders (lord, renegade) pick first, together, both with lord generals
  local seen, lord = {}, room:getLord()
  local renegade = H.byRole(room, "renegade")[1]
  local lord_req = rec.requests[1]
  check(lord_req.command == "AskForGeneral" and #lord_req.players == 2
    and table.contains(lord_req.players, lord) and table.contains(lord_req.players, renegade),
    "the two leaders are asked first, together")
  local leader_offered = {}
  for _, leader in ipairs{ lord, renegade } do
    local ld = lord_req.data[leader.id] or { {}, 0, false, false, "", "", { lord_pool = {} } }
    local offered, pool = ld[1], ld[7].lord_pool
    check(#offered == #pool + 4 and #pool >= 1 and #pool <= 3, "%s is offered %d lord generals + 4", leader.role, #pool)
    for _, g in ipairs(pool) do check(table.contains(Fk.lords, g), "%s is a lord general", g) end
    check(ld[2] == 2 and ld[3] == true and ld[5] == "sgs4v4_lord_choose", "leader request shape")
    check(U.isValidPick({ leader.general, st.backup[leader.id] }, offered, pool), "leader pick valid (<=1 lord general)")
    for _, g in ipairs(offered) do
      check(not leader_offered[g], "the leaders' candidates are disjoint")
      leader_offered[g] = true
    end
  end
  local lpools = { lord_req.data[lord.id][7].lord_pool, lord_req.data[renegade.id][7].lord_pool }
  check(#lpools[1] == #lpools[2], "both leaders get the same number of lord generals (%d/%d)", #lpools[1], #lpools[2])
  check(rec.requests[2].command == "AskForChoices" and #rec.requests[2].players == 2,
    "the two leaders choose which one is in play, together")
  -- the next general request goes to the 6 others (a picked general may first ask extra
  -- choices of its own, e.g. its kingdom, so search instead of using a fixed index)
  local all_idx = 3
  while rec.requests[all_idx] and rec.requests[all_idx].command ~= "AskForGeneral" do all_idx = all_idx + 1 end
  for k = 3, all_idx - 1 do
    check(rec.requests[k].command == "AskForChoices" and table.every(rec.requests[k].players, function(p)
      return p == lord or p == renegade end),
      "only the leaders' own choices before the others pick")
  end
  local all_req = rec.requests[all_idx] or { command = "?", players = {}, data = {} }
  check(all_req.command == "AskForGeneral" and #all_req.players == 6
    and not table.contains(all_req.players, lord) and not table.contains(all_req.players, renegade),
    "the 6 others are asked together")
  local ch_req = rec.requests[all_idx + 1] or { players = {} }
  check(ch_req.command == "AskForChoices" and #ch_req.players == 6, "6 main/backup choices")
  -- the leaders' generals in play are public before the others pick
  local cl, cr = ClientInstance:getPlayerById(lord.id), ClientInstance:getPlayerById(renegade.id)
  check(cl.general == lord.general and cr.general == renegade.general, "client sees both leaders' generals")
  for _, p in ipairs(room.players) do
    local g, b = p.general, st.backup[p.id]
    check(Fk.generals[g] ~= nil and Fk.generals[b] ~= nil and g ~= b, "two generals")
    check(not seen[g] and not seen[b], "no duplicate generals across players")
    seen[g], seen[b] = true, true
    check(not table.contains(room.general_pile, g) and not table.contains(room.general_pile, b), "picked generals left the pile")
    check(p.deputyGeneral == "" or p.deputyGeneral == nil, "no deputy")
    if p ~= lord and p ~= renegade and all_req.data[p.id] then
      local d = all_req.data[p.id]
      per_seen[#d[1]] = true
      check(U.isValidPick({ g, b }, d[1], nil), "pick comes from own candidates")
      check(not table.contains(d[1], lord.general) and not table.contains(d[1], renegade.general),
        "leaders' generals not dealt again")
    end
    local bonus = (p.role == "lord" or p.role == "renegade") and 1 or 0 -- both leaders +1
    local gen = Fk.generals[g]
    check(p.maxHp == gen.maxHp + bonus and p.hp == gen.hp + bonus, "%s hp %d/%d (general %d/%d, bonus %d)",
      g, p.hp, p.maxHp, gen.hp, gen.maxHp, bonus)
    if #p:getCardIds("h") ~= 4 and EXTRA then
      hand_modified = hand_modified + 1 -- an opening-hand skill of the extra pack
    else
      check(#p:getCardIds("h") == 4, "4 starting cards (%s has %d)", g, #p:getCardIds("h"))
    end
  end
  -- other players' candidate sets are disjoint
  local dealt = {}
  for _, p in ipairs(all_req.players) do
    for _, g in ipairs((all_req.data[p.id] or {})[1] or {}) do
      check(not dealt[g] and g ~= lord.general and g ~= st.backup[lord.id]
        and g ~= renegade.general and g ~= st.backup[renegade.id], "candidate sets disjoint")
      dealt[g] = true
    end
  end
  -- backup is secret: client 1 knows only its own
  for _, cp in ipairs(ClientInstance.players) do
    local m = cp:getMark(C.MARK_BACKUP)
    if cp.id == Self.id then check(m == st.backup[cp.id], "owner sees own backup")
    else check(m == 0, "backup of others is hidden") end
    if cp.id == Self.id then
      -- the backup mark is a qml mark: its text is the general's name, a click opens the general card
      local q = GetQmlMark("sgs4v4_general", C.MARK_BACKUP, cp.id)
      check(q.text == Fk:translate(st.backup[cp.id]) and q.qml and q.qml.name == "ViewGeneralPile"
        and q.qml.prop.cardNames[1] == st.backup[cp.id], "backup mark opens the general card (%s)", tostring(q.text))
    end
    check(cp.general == room:getPlayerById(cp.id).general, "client knows generals in play")
  end
  check(st.quota.A == 2 and st.quota.B == 2, "2 swaps per team")
  H.close(room)
end

local seats = {}
for s = 1, 8 do seats[s] = lord_seat_hist[s] or 0 end
printf("rooms=%d  lord seat histogram: %s  (lord in seat 1: %.1f%%, expected 12.5%%)",
  N, table.concat(seats, " "), 100 * lord_first / N)
local ids = {}
for id = 1, 8 do ids[id] = first_seat_hist[id] or 0 end
printf("which player id got seat 1: %s", table.concat(ids, " "))
local per = {}
for k in pairs(per_seen) do table.insert(per, k) end
printf("candidates dealt to each non-leader player: %s", table.concat(per, ","))
if EXTRA then printf("players whose opening hand was changed by a %s skill: %d", EXTRA, hand_modified) end
check(lord_first < N * 0.25, "seat 1 is not tied to the lord")
return H.finish("test_setup")
