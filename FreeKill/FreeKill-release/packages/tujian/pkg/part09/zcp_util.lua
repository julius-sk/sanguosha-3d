-- 谋张昌蒲用的计算工具：平分点数、算 24 点、德州扑克（Texas hold'em）比牌
local M = {}

--- 把若干张牌分成点数之和相等的两组，尽可能多用牌。返回 rest, g1, g2（都是牌 id 列表）
function M.bestSplit(ids)
  local n = #ids
  local best, bestUsed = nil, 0
  local assign = {}
  local function rec(i, s1, s2, used)
    if i > n then
      if s1 == s2 and s1 > 0 and used > bestUsed then
        bestUsed = used
        best = table.simpleClone(assign)
      end
      return
    end
    -- 剪枝：剩下的牌全用上也超不过当前最优
    if used + (n - i + 1) <= bestUsed then return end
    local num = Fk:getCardById(ids[i]).number
    for g = 1, 2 do
      assign[i] = g
      rec(i + 1, s1 + (g == 1 and num or 0), s2 + (g == 2 and num or 0), used + 1)
    end
    assign[i] = 0
    rec(i + 1, s1, s2, used)
  end
  rec(1, 0, 0, 0)
  local rest, g1, g2 = {}, {}, {}
  for i, id in ipairs(ids) do
    local g = best and best[i] or 0
    table.insert(g == 1 and g1 or (g == 2 and g2 or rest), id)
  end
  return rest, g1, g2
end

--- 这些点数用加减乘除（可加括号）能否算出 24
local function can24(nums)
  if #nums == 1 then return math.abs(nums[1] - 24) < 1e-6 end
  for i = 1, #nums do
    for j = 1, #nums do
      if i ~= j then
        local rest = {}
        for k = 1, #nums do if k ~= i and k ~= j then table.insert(rest, nums[k]) end end
        local a, b = nums[i], nums[j]
        local cands = { a + b, a - b, a * b }
        if math.abs(b) > 1e-9 then table.insert(cands, a / b) end
        for _, v in ipairs(cands) do
          table.insert(rest, v)
          if can24(rest) then return true end
          table.remove(rest)
        end
      end
    end
  end
  return false
end
M.can24 = can24

--- 用尽可能多的牌算出 24，返回用到的牌和剩下的牌
function M.best24(ids)
  local n = #ids
  for size = n, 1, -1 do
    -- 枚举所有 size 张的组合
    local idx = {}
    for i = 1, size do idx[i] = i end
    while true do
      local nums = {}
      for _, i in ipairs(idx) do table.insert(nums, Fk:getCardById(ids[i]).number) end
      if can24(nums) then
        local used, rest = {}, {}
        local chosen = {}
        for _, i in ipairs(idx) do chosen[i] = true table.insert(used, ids[i]) end
        for i = 1, n do if not chosen[i] then table.insert(rest, ids[i]) end end
        return used, rest
      end
      -- 下一个组合
      local k = size
      while k >= 1 and idx[k] == n - size + k do k = k - 1 end
      if k < 1 then break end
      idx[k] = idx[k] + 1
      for m = k + 1, size do idx[m] = idx[m - 1] + 1 end
    end
  end
  return {}, table.simpleClone(ids)
end

--- 5 张牌的德扑牌型分数（越大越好）：返回一个可比较的数列
local function score5(cards)
  local ranks, suits = {}, {}
  for _, c in ipairs(cards) do
    local r = c.number == 1 and 14 or c.number
    table.insert(ranks, r)
    suits[c.suit] = (suits[c.suit] or 0) + 1
  end
  table.sort(ranks, function(x, y) return x > y end)
  local flush = false
  for _, v in pairs(suits) do if v == 5 then flush = true end end
  local cnt = {}
  for _, r in ipairs(ranks) do cnt[r] = (cnt[r] or 0) + 1 end
  local uniq = {}
  for r, _ in pairs(cnt) do table.insert(uniq, r) end
  local straightHigh
  if #uniq == 5 then
    table.sort(uniq, function(x, y) return x > y end)
    if uniq[1] - uniq[5] == 4 then straightHigh = uniq[1] end
    if uniq[1] == 14 and uniq[2] == 5 and uniq[5] == 2 then straightHigh = 5 end
  end
  -- 按（张数，点数）排序，用于比较对子、三条等
  local groups = {}
  for r, c in pairs(cnt) do table.insert(groups, { c, r }) end
  table.sort(groups, function(x, y) if x[1] ~= y[1] then return x[1] > y[1] end return x[2] > y[2] end)
  local kick = {}
  for _, g in ipairs(groups) do table.insert(kick, g[2]) end
  local cat
  if straightHigh and flush then cat = 8 kick = { straightHigh }
  elseif groups[1][1] == 4 then cat = 7
  elseif groups[1][1] == 3 and groups[2] and groups[2][1] == 2 then cat = 6
  elseif flush then cat = 5 kick = ranks
  elseif straightHigh then cat = 4 kick = { straightHigh }
  elseif groups[1][1] == 3 then cat = 3
  elseif groups[1][1] == 2 and groups[2] and groups[2][1] == 2 then cat = 2
  elseif groups[1][1] == 2 then cat = 1
  else cat = 0 kick = ranks end
  local ret = { cat }
  for _, k in ipairs(kick) do table.insert(ret, k) end
  return ret
end
M.score5 = score5

local function cmp(a, b)
  for i = 1, math.max(#a, #b) do
    local x, y = a[i] or 0, b[i] or 0
    if x ~= y then return x > y and 1 or -1 end
  end
  return 0
end
M.cmp = cmp

--- 从若干张牌（id）中选最好的 5 张，返回分数
function M.bestHand(ids)
  local cards = table.map(ids, function(id) return Fk:getCardById(id) end)
  local n = #cards
  if n <= 5 then return score5(cards) end
  local best
  local idx = { 1, 2, 3, 4, 5 }
  while true do
    local pick = {}
    for _, i in ipairs(idx) do table.insert(pick, cards[i]) end
    local s = score5(pick)
    if not best or cmp(s, best) > 0 then best = s end
    local k = 5
    while k >= 1 and idx[k] == n - 5 + k do k = k - 1 end
    if k < 1 then break end
    idx[k] = idx[k] + 1
    for m = k + 1, 5 do idx[m] = idx[m - 1] + 1 end
  end
  return best
end

M.handNames = { "高牌", "一对", "两对", "三条", "顺子", "同花", "葫芦", "四条", "同花顺" }

return M
