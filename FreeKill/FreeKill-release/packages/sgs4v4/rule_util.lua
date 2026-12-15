-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- sgs4v4: pure rule helpers.
--
-- Nothing in this file touches the engine (no Fk, no Room), so every function
-- can be unit-tested in a bare Lua VM (see test/unit_deal.lua).
-- All house-rule numbers live in M.config; change them here.

local M = {}

------------------------------------------------------------------------
-- House-rule constants
------------------------------------------------------------------------
M.config = {
  --- number of players, fixed
  player_num = 8,
  --- backup-general swaps each team may perform per game ("每方两个名额")
  swap_quota_per_team = 2,
  --- cards the incoming backup general draws
  swap_draw_num = 4,
  --- leaders (lord and renegade, each): how many lord generals (generals owning a lord skill) are offered
  lord_pool_num = 3,
  --- leaders: how many ordinary generals are offered next to the lord generals
  lord_normal_num = 4,
  --- leaders: at most this many picks may come from the lord-general group
  lord_pool_max_pick = 1,
  --- everybody else: how many generals are dealt to pick from
  normal_candidate_num = 5,
  --- everybody ends up with this many generals (1 in play + 1 backup)
  pick_num = 2,
  --- kill reward: this + X (killer's team behind), this (even), max(this - X, 0) (ahead)
  kill_reward_base = 2,
}

--- The eight role cards. Team A = lord + 3 loyalists, team B = renegade + 3 rebels.
M.role_cards = {
  "lord", "loyalist", "loyalist", "loyalist",
  "renegade", "rebel", "rebel", "rebel",
}

M.TEAM_A = "A" -- lord side (主忠)
M.TEAM_B = "B" -- rebel side led by the renegade (反内)

local team_of_role = {
  lord = M.TEAM_A,
  loyalist = M.TEAM_A,
  renegade = M.TEAM_B,
  rebel = M.TEAM_B,
}

--- Team ("A"/"B") of a role string; nil for anything that is not one of ours.
---@param role string
---@return string?
function M.teamOfRole(role)
  return team_of_role[role]
end

---@param team string
---@return string
function M.otherTeam(team)
  return team == M.TEAM_A and M.TEAM_B or M.TEAM_A
end

--- Role of the leader whose elimination loses the game for `team`.
---@param team string
---@return string
function M.leaderRoleOf(team)
  return team == M.TEAM_A and "lord" or "renegade"
end

--- Winner string (roles joined by "+", the format Room:gameOver accepts).
---@param team string
---@return string
function M.winnerStringOf(team)
  return team == M.TEAM_A and "lord+loyalist" or "renegade+rebel"
end

------------------------------------------------------------------------
-- Seating / role deal
------------------------------------------------------------------------

--- True if the circular arrangement has `run` (default 4) members of the same
--- team sitting in consecutive seats. With 4+4 players this is exactly the
--- forbidden "one whole team sits together" layout.
---@param roles string[] @ role per seat, seat order
---@param run? integer
---@return boolean
function M.hasTeamBlock(roles, run)
  run = run or 4
  local n = #roles
  for start = 1, n do
    local team = team_of_role[roles[start]]
    local all_same = true
    for k = 1, run - 1 do
      if team_of_role[roles[(start - 1 + k) % n + 1]] ~= team then
        all_same = false
        break
      end
    end
    if all_same then return true end
  end
  return false
end

--- Deal the eight roles to eight seats, uniformly at random among all deals
--- that do NOT put a whole team in 4 consecutive (circular) seats.
--- Implementation: Fisher-Yates shuffle + redeal while the layout is forbidden
--- (rejection sampling keeps the result uniform over the allowed layouts).
---@param rand fun(n: integer): integer @ returns a uniform integer in [1, n]
---@return string[] roles, integer redeals
function M.dealRoles(rand)
  local redeals = 0
  while true do
    local roles = { table.unpack(M.role_cards) }
    for i = #roles, 2, -1 do
      local j = rand(i)
      roles[i], roles[j] = roles[j], roles[i]
    end
    if not M.hasTeamBlock(roles, 4) then
      return roles, redeals
    end
    redeals = redeals + 1
  end
end

--- Rotate a list so that element `first` becomes element 1 (order preserved).
--- Used for "随机一号位": a rotation keeps every neighbour relation intact.
---@generic T
---@param list T[]
---@param first integer
---@return T[]
function M.rotate(list, first)
  local ret = {}
  local n = #list
  for i = 0, n - 1 do
    ret[i + 1] = list[(first - 1 + i) % n + 1]
  end
  return ret
end

------------------------------------------------------------------------
-- Kill reward
------------------------------------------------------------------------

--- ====================== KILL REWARD FORMULA ======================
--- 用户裁定 2026-12-14（第 2 轮实战）：
---   X = |players of team A still in the game - players of team B still in the game|,
---   counted after the death has been resolved (a victim whose backup general comes on
---   still counts as "in the game").
---   killer's team has fewer players than the other (劣势方): draw 2 + X
---   equal:                                                     draw 2
---   killer's team has more players than the other (优势方):   draw max(2 - X, 0)
--- To change the rule, edit these two functions (and kill_reward_base above).
---@param in_game_a integer @ team A players still in the game
---@param in_game_b integer @ team B players still in the game
---@return integer
function M.killRewardX(in_game_a, in_game_b)
  return math.abs(in_game_a - in_game_b)
end

--- Cards drawn by a killer who killed a player of the other team.
---@param killer_side integer @ players of the killer's team still in the game
---@param other_side integer @ players of the other team still in the game
---@return integer
function M.killRewardDrawNum(killer_side, other_side)
  local x = M.killRewardX(killer_side, other_side)
  local base = M.config.kill_reward_base
  if killer_side < other_side then return base + x end
  if killer_side > other_side then return math.max(base - x, 0) end
  return base
end

------------------------------------------------------------------------
-- General selection
------------------------------------------------------------------------

--- How many lord generals each of the two leaders (lord, renegade) is offered, given how many
--- lord generals are in the pile: lord_pool_num each, split evenly when there are too few.
---@param lords_left integer
---@return integer
function M.leaderPoolNum(lords_left)
  return math.max(0, math.min(M.config.lord_pool_num, lords_left // 2))
end

--- How many candidates each non-leader player gets, given how many generals
--- are left in the pile after the two leaders have picked. The house rule wants 5;
--- when the installed general packages are too small we degrade gracefully
--- (never below pick_num). Returns nil when even 2 each is impossible.
---@param pile_size integer @ generals left in the pile
---@param nonlord_num integer @ players that still have to pick (6)
---@return integer?
function M.candidateNumFor(pile_size, nonlord_num)
  local per = math.min(M.config.normal_candidate_num, pile_size // nonlord_num)
  if per < M.config.pick_num then return nil end
  return per
end

--- Validate a general pick.
---@param chosen any @ what the client sent back
---@param offered string[] @ generals this player was shown
---@param lord_pool? string[] @ the lord-general group (lord only)
---@return boolean
function M.isValidPick(chosen, offered, lord_pool)
  if type(chosen) ~= "table" or #chosen ~= M.config.pick_num then return false end
  local seen, from_pool = {}, 0
  for _, g in ipairs(chosen) do
    if type(g) ~= "string" or seen[g] then return false end
    seen[g] = true
    local found = false
    for _, o in ipairs(offered) do
      if o == g then found = true break end
    end
    if not found then return false end
    if lord_pool then
      for _, l in ipairs(lord_pool) do
        if l == g then from_pool = from_pool + 1 break end
      end
    end
  end
  return from_pool <= M.config.lord_pool_max_pick
end

--- Can `to_select` still be added to `selected`? (client-side filter of the
--- choose-general box and server-side default choice share this.)
---@param to_select string
---@param selected string[]
---@param lord_pool? string[]
---@return boolean
function M.canPickMore(to_select, selected, lord_pool)
  if #selected >= M.config.pick_num then return false end
  for _, g in ipairs(selected) do
    if g == to_select then return false end
  end
  if not lord_pool then return true end
  local function inPool(g)
    for _, l in ipairs(lord_pool) do
      if l == g then return true end
    end
    return false
  end
  if not inPool(to_select) then return true end
  local n = 0
  for _, g in ipairs(selected) do
    if inPool(g) then n = n + 1 end
  end
  return n < M.config.lord_pool_max_pick
end

--- A random valid pick (used for timeouts and robots).
---@param offered string[]
---@param lord_pool? string[]
---@param rand fun(n: integer): integer
---@return string[]
function M.randomPick(offered, lord_pool, rand)
  local pool = { table.unpack(offered) }
  local ret = {}
  while #ret < M.config.pick_num and #pool > 0 do
    local g = table.remove(pool, rand(#pool))
    if M.canPickMore(g, ret, lord_pool) then
      table.insert(ret, g)
    end
  end
  return ret
end

return M
