-- part12 shared helpers (original)
local U12 = {}

--- 「任意【杀】」的种类：普通、火、雷、冰、毒（用户裁定毒是第四种属性；冰杀在 174 张牌堆里）。
--- 只返回本局已登记的牌名。
U12.SLASH_KINDS = { "slash", "fire__slash", "thunder__slash", "ice__slash", "tj_poison__slash" }

function U12.slashKinds()
  return table.filter(U12.SLASH_KINDS, function(n) return Fk.all_card_types[n] ~= nil end)
end

--- 本回合 player 使用过的【杀】的种类（牌名）
---@param player ServerPlayer
function U12.usedSlashKinds(player)
  local ret = {}
  player.room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
    local use = e.data
    if use.from == player and use.card.trueName == "slash" then
      table.insertIfNeed(ret, use.card.name)
    end
  end, Player.HistoryTurn)
  return ret
end

--- 只匹配给定 id 的牌的 pattern（Exppattern 第 7 段是牌 id）
---@param ids integer[]
function U12.idPattern(ids)
  if #ids == 0 then return "." .. "|.|.|.|.|.|-1" end
  return ".|.|.|.|.|.|" .. table.concat(ids, ",")
end

--- 牌的三个维度：类别 / 花色 / 牌名字数
U12.DIMS = { "type", "suit", "len" }
---@param card Card
function U12.dimValue(card, dim)
  if dim == "type" then return card.type
  elseif dim == "suit" then return card.suit
  else return card:getNameLength() end
end

--- 点数能否排成等差（含公差 0）/ 等比 / 广义斐波那契数列（不看给出的顺序）。谋陈群「法恩」用。
---@param nums integer[]
function U12.isSequence(nums)
  local n = #nums
  if n <= 2 then return true end
  local s = table.simpleClone(nums)
  table.sort(s)
  local arith, geo = true, true
  for i = 2, n - 1 do
    if s[i] - s[i - 1] ~= s[i + 1] - s[i] then arith = false end
    if s[i] * s[i] ~= s[i - 1] * s[i + 1] then geo = false end
  end
  if arith or geo then return true end
  -- 广义斐波那契：枚举有序的前两项，之后各项唯一确定
  for i = 1, n do
    for j = 1, n do
      if i ~= j then
        local pool = table.simpleClone(nums)
        local x, y = nums[i], nums[j]
        table.removeOne(pool, x)
        table.removeOne(pool, y)
        local ok = true
        for _ = 3, n do
          local z = x + y
          if not table.removeOne(pool, z) then ok = false break end
          x, y = y, z
        end
        if ok then return true end
      end
    end
  end
  return false
end

Fk:loadTranslationTable{
  ["tj12_dim_type"] = "类别",
  ["tj12_dim_suit"] = "花色",
  ["tj12_dim_len"] = "字数",
}

-- ===== 电脑 AI 共用（只给 addAI 的策略用，不影响技能效果）=====

--- 技能效果里又发起 askToUseActiveSkill（选人、弃牌、虚拟牌面板……）时，当前技能的 ActiveStrategy 会先被找到：
--- 转交给那个面板技能自己的策略。用法：local fw, r, v = U12.aiForward(self, ai); if fw then return r, v end
function U12.aiForward(self, ai)
  if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
    local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
    if aux and aux ~= self then return true, aux:think(ai) end
    return true, nil
  end
  return false
end

--- 视为使用 names 中一张（无子牌）的最佳目标：返回 tos, 收益, 牌名。eval_name 给出时按该牌名的效果估值。
function U12.aiBestVirtual(ai, names, extra, skill_name, eval_name)
  local player = ai.player
  local best, best_val, best_name = nil, -math.huge, nil
  for _, name in ipairs(names) do
    local card = Fk:cloneCard(name)
    card.skillName = skill_name
    local sim_card = card
    if eval_name then
      sim_card = Fk:cloneCard(eval_name)
      sim_card.skillName = skill_name
    end
    local n = card:getSkill(player):getMinTargetNum(player)
    local options = {}
    if n == 0 then
      options = { {} }
    elseif n == 1 then
      for _, p in ipairs(card:getAvailableTargets(player, extra)) do table.insert(options, { p }) end
    end
    for _, tos in ipairs(options) do
      local sim = #tos > 0 and tos or card:getDefaultTarget(player, extra)
      if #sim > 0 then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = player, tos = sim, card = sim_card }
        end)
        if v > best_val then best, best_val, best_name = tos, v, name end
      end
    end
  end
  return best, best_val, best_name
end

--- askToUseVirtualCard（virtual_viewas 面板）的 ActiveStrategy.think：收益超过 min_val 才用
function U12.aiVirtualThink(self, ai, min_val)
  if ai.data[1] ~= "virtual_viewas" then
    local _, r, v = U12.aiForward(self, ai)
    return r, v
  end
  local extra = ai.data[4] or {}
  local tos, v, name = U12.aiBestVirtual(ai, extra.choices or {}, extra, self.skill_name)
  if tos and v > (min_val or 0) then return { {}, tos, name }, v end
end

--- 最不值钱的若干张（ids 原地排序）
function U12.aiCheapest(ai, ids, n)
  ai:sortCards(ids, "keep_value")
  return table.slice(ids, 1, n + 1)
end

return U12
