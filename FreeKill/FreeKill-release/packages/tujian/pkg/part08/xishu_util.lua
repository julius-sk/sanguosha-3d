-- 谋葛玄「习术」的公共函数（「仙隐」第 3 项要在出牌阶段外发动一次「习术」）
local M = {}

-- 花色 -> 牌名。字母牌（letter card）= 点数为 A、J、Q、K 的牌
M.MAP = {
  [Card.Diamond] = "tj179__time_flying",  -- 斗转星移（图鉴版，见 part07 鉴古；用户裁定 2026-12-12）
  [Card.Heart] = "tj179__substituting",   -- 李代桃僵（图鉴版，见 part07 鉴古）
  [Card.Spade] = "tj__replace_fake",    -- 偷梁换柱（图鉴版）
  [Card.Club] = "graft_flower",         -- 移花接木
}

function M.isLetter(card)
  return card.number == 1 or card.number >= 11
end

--- 这张牌现在能不能用来发动习术（该花色那一项本阶段没用过、对应的牌存在）
---@param player Player
---@param id integer
function M.usable(player, id)
  local card = Fk:getCardById(id)
  local name = M.MAP[card.suit]
  return name ~= nil and M.isLetter(card) and Fk.all_card_types[name] ~= nil and
    player:getMark("tj238__xishu_" .. card:getSuitString() .. "-phase") == 0
end

---@param player Player
---@param id integer
---@return Card?
function M.viewAs(player, id)
  local card = Fk:getCardById(id)
  local name = M.MAP[card.suit]
  if not name or not Fk.all_card_types[name] then return end
  local c = Fk:cloneCard(name)
  c.skillName = "tj238__xishu"
  c:addSubcard(id)
  return c
end

--- 在出牌阶段外发动一次习术：选一张字母牌，按花色转化使用
---@param player ServerPlayer
---@return boolean
function M.invoke(player)
  local room = player.room
  local ids = table.filter(player:getCardIds("he"), function(id)
    if not M.usable(player, id) then return false end
    local c = M.viewAs(player, id)
    return c ~= nil and player:canUse(c, { bypass_times = true })
  end)
  if #ids == 0 then return false end
  local cards = room:askToCards(player, {
    min_num = 1, max_num = 1, include_equip = true,
    pattern = tostring(Exppattern{ id = ids }),
    skill_name = "tj238__xishu", prompt = "#tj238__xishu-invoke", cancelable = true,
  })
  if #cards == 0 then return false end
  local card = Fk:getCardById(cards[1])
  local use = room:askToUseVirtualCard(player, {
    name = M.MAP[card.suit],
    subcards = cards,
    skill_name = "tj238__xishu",
    cancelable = true,
    extra_data = { bypass_times = true },
    skip = true,
  })
  if not use then return false end
  room:setPlayerMark(player, "tj238__xishu_" .. card:getSuitString() .. "-phase", 1)
  room:useCard(use)
  return true
end

return M
