-- 领域（domain）的公共函数。用法：local D = require "packages.tujian.pkg.domain_util"
--
-- 用户裁定（docs/rules-glossary.md「领域 X」）：与你座次（seat）之差不大于 X 的角色是你领域内的角色。
--   * 只看开局座位间隔（环形，取较短的一侧），不受坐骑和任何加减距离的技能影响，所以这里不用 distanceTo；
--   * 角色阵亡不改变座次之差（死人仍占座位）；
--   * 没写「其他角色」时包含自己（差为 0）。
--
-- 召唤单位（summoned unit，见 summon_util.lua）是中途加进来、还会移动的额外座位，会改变 player.seat。
-- 这里的取舍：计算座次差时**不数召唤单位的座位**（否则召唤一个单位就把旁边的人挤出领域）；
-- 召唤单位自己没有开局座位，按它的召唤者（owner）的座位算；已死亡的单位不在任何领域内。
--
-- 所有函数在服务端和客户端都能用（手牌上限之类的状态技要在客户端算）。
local D = {}

local OWNER = "tj_summon_owner" -- 与 summon_util.lua 的 S.OWNER 相同

--- 是不是召唤单位占的座位（存活或已死亡）
---@param p Player
---@return boolean
function D.isUnitSeat(p)
  if p.tj_is_unit then return true end -- 服务端记号，死亡后仍在
  if p:getMark("tj_unit-noclear") ~= 0 then return true end -- 单位身份标签（S.UNIT_TAG），死亡后仍在、客户端可见
  if p:getMark(OWNER) ~= 0 then return true end
  -- 客户端看不到 tj_is_unit，死亡单位的标记也被清空了：单位武将都是隐藏武将（total_hidden）
  local g = Fk.generals[p.general]
  return g ~= nil and g.total_hidden == true
end

--- 开局座位表：按座次排好、去掉召唤单位的全部角色（含死人）
---@param room AbstractRoom
---@return Player[]
function D.seats(room)
  local list = table.filter(room.players, function(p) return not D.isUnitSeat(p) end)
  table.sort(list, function(a, b) return a.seat < b.seat end)
  return list
end

--- 用来算座次的角色：召唤单位换成它的召唤者
---@param p Player
---@return Player?
local function anchor(p)
  if not D.isUnitSeat(p) then return p end
  local id = p:getMark(OWNER)
  if id == 0 then return nil end
  local owner = Fk:currentRoom():getPlayerById(id)
  if owner == nil or D.isUnitSeat(owner) then return nil end
  return owner
end

--- 两名角色的座次之差（环形，取较短的一侧）。算不出来（已死亡的召唤单位）时返回 nil。
---@param a Player
---@param b Player
---@return integer?
function D.seatDiff(a, b)
  local pa, pb = anchor(a), anchor(b)
  if pa == nil or pb == nil then return nil end
  if pa == pb then return 0 end
  local list = D.seats(Fk:currentRoom())
  local ia, ib = table.indexOf(list, pa), table.indexOf(list, pb)
  if ia < 1 or ib < 1 then return nil end
  local n = #list
  local d = math.abs(ia - ib)
  return math.min(d, n - d)
end

--- p 是否在 owner 的「领域 x」内（包含 owner 自己）
---@param owner Player
---@param p Player
---@param x integer
---@return boolean
function D.inDomain(owner, p, x)
  if owner == p then return true end
  local d = D.seatDiff(owner, p)
  return d ~= nil and d <= x
end

--- owner 的「领域 x」内的存活角色，按行动顺序
---@param owner Player
---@param x integer
---@param include_self? boolean 默认包含自己；牌面写「其他角色」时传 false
---@return Player[]
function D.domainPlayers(owner, x, include_self)
  if include_self == nil then include_self = true end
  return table.filter(Fk:currentRoom().alive_players, function(p)
    if p == owner then return include_self end
    return D.inDomain(owner, p, x)
  end)
end

return D
