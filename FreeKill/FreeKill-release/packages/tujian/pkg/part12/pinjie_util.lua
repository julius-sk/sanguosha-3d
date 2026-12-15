-- 谋陈群「品阶」：创律、品第共用。original.
-- 品阶记在角色标记 @tj032__pinjie（1 最高 … 9 最低；0 = 没有品阶）。
-- 判断（待用户确认）：品阶在 1～9 之间夹住（-1 / -2X 不低于 1，+2X 不高于 9），分配后允许重复。
local P = {}
P.MARK = "@tj032__pinjie"

---@param p Player
function P.get(p)
  return p:getMark(P.MARK)
end

---@param p ServerPlayer
function P.has(p)
  return p:getMark(P.MARK) ~= 0
end

--- 品阶数加 n（n 可为负），结果夹在 1～9
---@param p ServerPlayer
function P.change(p, n)
  if not P.has(p) then return end
  local v = math.max(1, math.min(9, P.get(p) + n))
  p.room:setPlayerMark(p, P.MARK, v)
end

Fk:loadTranslationTable{
  [P.MARK] = "品阶",
}

return P
