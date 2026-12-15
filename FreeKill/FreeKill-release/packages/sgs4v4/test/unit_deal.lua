-- SPDX-License-Identifier: GPL-3.0-or-later
-- Pure unit tests of rule_util.lua (no engine needed).
--   python packages/sgs4v4/test/luarun.py packages/sgs4v4/test/unit_deal.lua [deals]
local out = __host_write
local function printf(fmt, ...) out(string.format(fmt, ...) .. "\n") end
local U = dofile("packages/sgs4v4/rule_util.lua")

local N = tonumber(__args[1]) or 200000
local fails = 0
local function check(cond, msg)
  if not cond then fails = fails + 1; printf("FAIL: %s", msg) end
end

-- 1. hasTeamBlock agrees with a brute-force definition on all 8! orders
local function brute(roles)
  for s = 0, 7 do
    local t = U.teamOfRole(roles[s + 1])
    if U.teamOfRole(roles[(s + 1) % 8 + 1]) == t and U.teamOfRole(roles[(s + 2) % 8 + 1]) == t
      and U.teamOfRole(roles[(s + 3) % 8 + 1]) == t then return true end
  end
  return false
end
local perms, blocked = 0, 0
local function permute(a, k)
  if k == 1 then
    perms = perms + 1
    local b = U.hasTeamBlock(a)
    if b then blocked = blocked + 1 end
    if b ~= brute(a) then fails = fails + 1 end
    return
  end
  for i = 1, k do
    a[i], a[k] = a[k], a[i]
    permute(a, k - 1)
    a[i], a[k] = a[k], a[i]
  end
end
permute({ table.unpack(U.role_cards) }, 8)
-- team patterns: C(8,4)=70, of which 8 are "4 in a row" -> 8/70 of all orders
printf("permutations=%d forbidden=%d (expected %d)", perms, blocked, 40320 * 8 // 70)
check(perms == 40320 and blocked == 40320 * 8 // 70, "forbidden layout count")

-- 2. many random deals over many seeds
local redeals_total, lord_seat, pattern_count = 0, {}, {}
for seed = 1, 50 do
  math.randomseed(seed)
  for _ = 1, N // 50 do
    local roles, redeals = U.dealRoles(function(n) return math.random(n) end)
    redeals_total = redeals_total + redeals
    check(#roles == 8, "8 roles")
    local cnt = {}
    for i, r in ipairs(roles) do
      cnt[r] = (cnt[r] or 0) + 1
      if r == "lord" then lord_seat[i] = (lord_seat[i] or 0) + 1 end
    end
    check(cnt.lord == 1 and cnt.loyalist == 3 and cnt.renegade == 1 and cnt.rebel == 3, "role multiset")
    check(not U.hasTeamBlock(roles) and not brute(roles), "no 4 in a row")
    local key = {}
    for i, r in ipairs(roles) do key[i] = U.teamOfRole(r) end
    key = table.concat(key)
    pattern_count[key] = (pattern_count[key] or 0) + 1
  end
end
local npat, minc, maxc = 0, math.huge, 0
for _, c in pairs(pattern_count) do
  npat = npat + 1
  minc = math.min(minc, c); maxc = math.max(maxc, c)
end
printf("deals=%d redeals=%d (%.1f%%, expected 11.4%%) team-patterns seen=%d (expected 62) min/max per pattern=%d/%d",
  N, redeals_total, 100 * redeals_total / (N + redeals_total), npat, minc, maxc)
check(npat == 62, "all 62 allowed team patterns occur")
check(maxc < minc * 1.25, "patterns roughly uniform")
local seats = {}
for i = 1, 8 do seats[i] = lord_seat[i] or 0 end
printf("lord seat histogram before rotation: %s", table.concat(seats, " "))

-- 3. rotation ("random seat 1") keeps the constraint and is a pure rotation
for first = 1, 8 do
  local r = U.rotate({ 1, 2, 3, 4, 5, 6, 7, 8 }, first)
  check(r[1] == first and #r == 8, "rotate first")
  for i = 1, 8 do check(r[i % 8 + 1] == r[i] % 8 + 1, "rotate keeps neighbours") end
end

-- 4. kill reward formula
-- killRewardDrawNum(killer's side, other side): behind 2+X, even 2, ahead max(2-X, 0)
check(U.killRewardX(4, 4) == 0 and U.killRewardDrawNum(4, 4) == 2, "4v4 -> 2")
check(U.killRewardX(4, 3) == 1 and U.killRewardX(3, 4) == 1, "X is symmetric")
check(U.killRewardDrawNum(3, 4) == 3 and U.killRewardDrawNum(4, 3) == 1, "behind 3v4 -> 3, ahead 4v3 -> 1")
check(U.killRewardDrawNum(1, 4) == 5 and U.killRewardDrawNum(0, 4) == 6, "behind 1v4 -> 5, 0v4 -> 6")
check(U.killRewardDrawNum(4, 2) == 0 and U.killRewardDrawNum(4, 0) == 0, "ahead by 2+ -> 0, never negative")
-- leaders' lord-general groups
check(U.leaderPoolNum(100) == 3 and U.leaderPoolNum(6) == 3 and U.leaderPoolNum(5) == 2, "leader pool 3 each, split when few")
check(U.leaderPoolNum(3) == 1 and U.leaderPoolNum(1) == 0 and U.leaderPoolNum(0) == 0, "leader pool split evenly")

-- 5. pick validation
local pool = { "L1", "L2", "L3" }
local offered = { "L1", "L2", "L3", "a", "b", "c", "d" }
check(U.isValidPick({ "L1", "a" }, offered, pool), "1 lord + 1 normal")
check(U.isValidPick({ "a", "b" }, offered, pool), "0 lord + 2 normal")
check(not U.isValidPick({ "L1", "L2" }, offered, pool), "2 lords rejected")
check(not U.isValidPick({ "a", "a" }, offered, pool), "duplicate rejected")
check(not U.isValidPick({ "a", "zz" }, offered, pool), "foreign general rejected")
check(not U.isValidPick({ "a" }, offered, pool) and not U.isValidPick("a", offered, pool), "wrong size rejected")
check(U.canPickMore("L2", { "a" }, pool) and not U.canPickMore("L2", { "L1" }, pool), "filter")
math.randomseed(7)
local two_lords = 0
for _ = 1, 20000 do
  local p = U.randomPick(offered, pool, function(n) return math.random(n) end)
  if not U.isValidPick(p, offered, pool) then two_lords = two_lords + 1 end
end
check(two_lords == 0, "randomPick always valid")
check(U.candidateNumFor(23, 7) == 3 and U.candidateNumFor(100, 7) == 5 and U.candidateNumFor(13, 7) == nil, "candidate numbers")

printf("%s (%d failures)", fails == 0 and "UNIT TESTS PASSED" or "UNIT TESTS FAILED", fails)
return fails == 0
