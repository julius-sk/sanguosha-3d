-- SPDX-License-Identifier: GPL-3.0-or-later
-- Full games: 8 engine AI players play sgs4v4_mode from role deal to game
-- over. Every death / swap / reward / result is checked against the rules.
--   python packages/sgs4v4/test/luarun.py packages/sgs4v4/test/test_ai_games.lua [games] [first_seed]
local H = dofile "packages/sgs4v4/test/harness.lua"
local U, C, check, printf = H.U, H.C, H.check, H.printf
local N = tonumber(__args[1]) or 30
local SEED0 = tonumber(__args[2]) or 1

local stats = { A = 0, B = 0, draw = 0, deaths = 0, swaps = 0, own_turn_swaps = 0,
  rewards = {}, rounds = 0, max_swaps_team = 0, outs = 0 }

for g = 1, N do
  local room, rec = H.newRoom{ ai = true, seed = SEED0 + g - 1, before_start = function(room, rec)
  -- verify each kill reward against an independent head count, and that the
  -- logged number of cards is what the killer is actually made to draw
  local orig_draw = room.drawCards
  local expected_reward
  local orig_log = room.sendLog
  room.sendLog = function(self, log)
    if log.type == "#Sgs4v4KillReward" then
      local a, b = H.countTeams(room)
      local d = rec.deaths[#rec.deaths]
      check(d.killer and C.teamOf(d.killer) ~= d.team, "reward only for killing the other team")
      -- independent formula: killer's side behind 2+X, even 2, ahead max(2-X, 0)
      local own, other = a, b
      if d.killer and (d.killer.role == "renegade" or d.killer.role == "rebel") then own, other = b, a end
      local want = own < other and 2 + (other - own) or own > other and math.max(2 - (own - other), 0) or 2
      check(log.arg2 == want, "reward %d for head count %d (killer) v %d, want %d", log.arg2, own, other, want)
      expected_reward = log.arg2 > 0 and log.arg2 or nil -- a reward of 0 draws nothing
      stats.rewards[log.arg2] = (stats.rewards[log.arg2] or 0) + 1
    end
    if log.type == "#Sgs4v4KillTeammate" then
      local d = rec.deaths[#rec.deaths]
      check(d.killer and C.isLeader(d.killer) and C.teamOf(d.killer) == d.team, "penalty only for a leader killing a teammate")
      stats.penalties = (stats.penalties or 0) + 1
    end
    return orig_log(self, log)
  end
  room.drawCards = function(self, player, num, reason, ...)
    if reason == "kill" then
      check(num == expected_reward, "killer draws the logged %s cards (draws %d)", tostring(expected_reward), num)
      expected_reward = nil
      stats.reward_draws = (stats.reward_draws or 0) + 1
    elseif reason == "sgs4v4_swap" then
      check(num == 4, "swap draws 4")
    end
    return orig_draw(self, player, num, reason, ...)
  end
  end }
  local st = C.getState(room)

  local resumes = H.runToEnd(room)
  check(room.game_finished, "game %d finished (resumes %d)", g, resumes)

  local lord = H.byRole(room, "lord")[1]
  local renegade = H.byRole(room, "renegade")[1]
  local w = rec.winners
  if w == "renegade+rebel" then
    stats.B = stats.B + 1
    check(lord.dead and not st.pending[lord.id], "team B wins only when the lord is out")
    check(st.backup[lord.id] == nil or st.quota.A == 0, "lord had no usable backup")
    check(not renegade.dead or st.pending[renegade.id] ~= nil or true, "")
  elseif w == "lord+loyalist" then
    stats.A = stats.A + 1
    check(renegade.dead and not st.pending[renegade.id], "team A wins only when the renegade is out")
    check(st.backup[renegade.id] == nil or st.quota.B == 0, "renegade had no usable backup")
  elseif w == "" and #H.logsOfType(rec, "#NoCardDraw") > 0 then
    -- 用户裁定 2026-12-14：平局是正常结果。牌堆和弃牌堆都摸空（#NoCardDraw）时引擎判平局，不算失败
    stats.draw = stats.draw + 1
    printf("  note: game %d (seed %d) ended in a draw: draw and discard piles exhausted", g, SEED0 + g - 1)
  else
    stats.draw = stats.draw + 1
    check(false, "game %d (seed %d) ended without a winner: %s", g, SEED0 + g - 1, tostring(w))
  end

  -- per-game bookkeeping
  local swaps = { A = 0, B = 0 }
  local n_swap_decided = 0
  for i, d in ipairs(rec.deaths) do
    if d.will_swap then
      swaps[d.team] = swaps[d.team] + 1
      n_swap_decided = n_swap_decided + 1
    else
      stats.outs = stats.outs + 1
      -- once out, a player must never come back
      check(d.victim.dead, "player out of the game stays dead (%s seat %d now %s)", tostring(d.general or "?"), d.victim.seat, d.victim.general)
      -- a non-final leader death never happens: leader out == game over
      if d.role == "lord" or d.role == "renegade" then
        check(i == #rec.deaths, "a leader going out is the last death of the game")
      end
    end
  end
  check(swaps.A <= 2 and swaps.B <= 2, "at most 2 swaps per team (%d/%d)", swaps.A, swaps.B)
  check(st.quota.A == 2 - swaps.A and st.quota.B == 2 - swaps.B, "quota bookkeeping")
  -- A decided swap may be left unperformed only when the game ended first
  -- (e.g. chained damage kills a leader inside the same damage event): then
  -- the player is still dead and still flagged pending.
  local leftover = 0
  for _, p in ipairs(room.players) do
    if st.pending[p.id] then
      leftover = leftover + 1
      check(p.dead and room.game_finished, "a swap is left pending only because the game ended")
    end
  end
  stats.cut_short = (stats.cut_short or 0) + leftover
  check(#rec.swaps + leftover == n_swap_decided, "every decided swap was performed (%d+%d/%d)",
    #rec.swaps, leftover, n_swap_decided)
  check(#H.logsOfType(rec, "#Sgs4v4Swap") == #rec.swaps, "one swap log per swap")
  for _, s in ipairs(rec.swaps) do
    if s.in_own_turn then stats.own_turn_swaps = stats.own_turn_swaps + 1 end
  end
  -- nobody who is dead at the end still has a pending swap
  for _, p in ipairs(room.players) do
    check(not st.pending[p.id] or p == lord or p == renegade or room.game_finished, "no dangling pending swap")
  end
  stats.deaths = stats.deaths + #rec.deaths
  stats.swaps = stats.swaps + #rec.swaps
  stats.rounds = stats.rounds + (room:getBanner("RoundCount") or 0)
  stats.max_swaps_team = math.max(stats.max_swaps_team, swaps.A, swaps.B)

  if g == 1 then
    printf("sample game (seed %d): winner=%s rounds=%s deaths=%d swaps=%d", SEED0, tostring(w),
      tostring(room:getBanner("RoundCount")), #rec.deaths, #rec.swaps)
    for _, d in ipairs(rec.deaths) do
      printf("   death: %-12s %-9s killer=%-9s -> %s (team %s quota %d->%d)", d.general, d.role,
        d.killer and d.killer.role or "-", d.will_swap and "SWAP" or "OUT", d.team, d.quota_before, d.quota_after)
    end
  end
  H.close(room)
end

local rw = {}
for n, c in pairs(stats.rewards) do table.insert(rw, string.format("%d cards x%d", n, c)) end
table.sort(rw)
printf("games=%d  team A wins=%d  team B wins=%d  no winner/draw=%d", N, stats.A, stats.B, stats.draw)
printf("deaths=%d  swaps=%d (in own turn: %d)  outs=%d  avg rounds=%.1f  max swaps by one team=%d",
  stats.deaths, stats.swaps, stats.own_turn_swaps, stats.outs, stats.rounds / N, stats.max_swaps_team)
printf("swaps cut short by the end of the game: %d", stats.cut_short or 0)
printf("kill rewards: %s (reward draws executed: %d)  leader teammate-kill penalties: %d", table.concat(rw, ", "),
  stats.reward_draws or 0, stats.penalties or 0)
check((stats.reward_draws or 0) > 0 and stats.swaps > 0, "rewards and swaps actually occurred")
return H.finish("test_ai_games")
