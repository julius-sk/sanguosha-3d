-- 张鲁的「米」（米道 / 布施共用）。用法：local M = require "packages.tujian.pkg.part10.mi_util"
--
-- 「米」= 张鲁装备区或判定区里、由技能放进去的基本牌：
--   * 装备区：照贺齐「戎甲」的做法，作为空白装备（<栏位>__tj_blank，见 pkg/cards）的实体牌占一个空装备栏；
--   * 判定区：照官方「蓄谋」（utility 包 Utility.premeditate）的做法，作为一张虚拟延时锦囊的实体牌放进判定区。
--     包装牌（wrapper card）是 tj311__mi（在 part10/generals.lua 里登记）：没有牌的效果，判定阶段引擎会跳过它；
--     不直接用官方的 premeditate，是因为别的技能启用蓄谋规则后，判定阶段会来问要不要使用它。
-- 哪些牌是「米」记在张鲁的角色标记 tj311_mi（牌 id 列表）里；牌离开他的装备区 / 判定区后自动不再算。
local M = {}

M.MARK = "tj311_mi"       -- 角色标记：是「米」的牌 id 列表
M.WRAPPER = "tj311__mi"   -- 判定区包装牌的牌名
M.JUDGE = "tj311_judge"   -- 「判定区」这个位置的选项名
-- 用户裁定（2026-12-11）：每名角色的判定区有 3+N 个空位，N 个只能用来蓄谋（蓄谋牌数量不限）。
-- 所以「米」和延时锦囊共用 3 个普通空位，蓄谋牌不占；普通空位满了以后延时锦囊贴不上（见米道的 prohibit 效果）。
M.JUDGE_CAP = 3

--- 判定区里占普通空位的牌数（蓄谋牌不算）
---@param player Player
---@return integer
function M.judgeUsed(player)
  return #table.filter(player:getCardIds("j"), function(id)
    local v = player:getVirtualEquip(id)
    return not (v and v.name == "premeditate")
  end)
end

local slot_names = {
  [Player.WeaponSlot] = "weapon",
  [Player.ArmorSlot] = "armor",
  [Player.OffensiveRideSlot] = "offensive_horse",
  [Player.DefensiveRideSlot] = "defensive_horse",
  [Player.TreasureSlot] = "treasure",
}

--- 场上的「米」
---@param player Player
---@return integer[]
function M.rice(player)
  local mark = player:getTableMark(M.MARK)
  if #mark == 0 then return {} end
  return table.filter(player:getCardIds("ej"), function(id) return table.contains(mark, id) end)
end

--- 能放「米」的空位：空装备栏（栏位名）和判定区（M.JUDGE，每个空位一项）
---@param player Player
---@return string[]
function M.emptySlots(player)
  local ret = {}
  local seen = {}
  for _, slot in ipairs(player.equipSlots) do
    if slot_names[slot] and not seen[slot] and player:hasEmptyEquipSlot(Util.convertSubtypeAndEquipSlot(slot)) then
      seen[slot] = true
      table.insert(ret, slot)
    end
  end
  if not table.contains(player.sealedSlots, Player.JudgeSlot) then
    for _ = 1, M.JUDGE_CAP - M.judgeUsed(player) do
      table.insert(ret, M.JUDGE)
    end
  end
  return ret
end

--- 把若干张牌作为「米」放进张鲁的空位（一次移动）。slots[i] 是第 i 张牌的位置；缺省时按 emptySlots 的顺序填。
--- 放不下的牌不动。返回成功放入的牌。
---@param player ServerPlayer
---@param ids integer[]
---@param skill_name string
---@param slots? string[]
---@param proposer? ServerPlayer
---@return integer[]
function M.put(player, ids, skill_name, slots, proposer)
  local room = player.room
  local empty = M.emptySlots(player)
  local moves, done = {}, {}
  for i, id in ipairs(ids) do
    local slot = slots and slots[i]
    if not slot or not table.contains(empty, slot) then slot = empty[1] end
    if not slot then break end
    table.removeOne(empty, slot)
    local wrapper, area
    if slot == M.JUDGE then
      wrapper = Fk:cloneCard(M.WRAPPER)
      area = Card.PlayerJudge
    else
      wrapper = Fk:cloneCard(slot_names[slot] .. "__tj_blank")
      area = Card.PlayerEquip
    end
    wrapper:addSubcard(id)
    table.insert(moves, {
      ids = { id },
      from = room:getCardOwner(id),
      to = player,
      toArea = area,
      moveReason = fk.ReasonPut,
      skillName = skill_name,
      proposer = proposer or player,
      moveVisible = true,
      virtualEquip = wrapper,
    })
    table.insert(done, id)
  end
  if #moves == 0 then return {} end
  -- 先记标记再移动：这样移动结束时「米」的数量已经是新的（布施靠这个发现数量变化）
  local mark = player:getTableMark(M.MARK)
  for _, id in ipairs(done) do table.insertIfNeed(mark, id) end
  room:setPlayerMark(player, M.MARK, mark)
  room:moveCards(table.unpack(moves))
  return table.filter(done, function(id) return table.contains(player:getCardIds("ej"), id) end)
end

--- 让 chooser 为一张牌选一个空位（只有一种位置时不问）
---@param player ServerPlayer 张鲁
---@param chooser ServerPlayer
---@param skill_name string
---@param prompt? string
---@return string?
function M.askSlot(player, chooser, skill_name, prompt)
  local choices = {}
  for _, s in ipairs(M.emptySlots(player)) do table.insertIfNeed(choices, s) end
  if #choices == 0 then return nil end
  if #choices == 1 then return choices[1] end
  return chooser.room:askToChoice(chooser, { choices = choices, skill_name = skill_name, prompt = prompt })
end

--- 清掉已经不在装备区 / 判定区的「米」记录
---@param player ServerPlayer
function M.cleanup(player)
  local mark = player:getTableMark(M.MARK)
  if #mark == 0 then return end
  local area = player:getCardIds("ej")
  local keep = table.filter(mark, function(id) return table.contains(area, id) end)
  if #keep ~= #mark then
    player.room:setPlayerMark(player, M.MARK, #keep > 0 and keep or 0)
  end
end

Fk:loadTranslationTable{
  ["tj311_judge"] = "判定区",
  ["tj311__mi"] = "米",
  [":tj311__mi"] = "张鲁置于判定区的“米”。占用判定区的一个位置，没有判定效果。",
}

return M
