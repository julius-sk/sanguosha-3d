-- 大小王的转化：手里有大小王时获得的附加技能。
-- 可选牌名只取 4v4 牌堆（cards/deck.lua）里实际有的基本牌 / 锦囊牌，
-- 不含武将专属牌、时期锦囊（如陈寿【鉴古】的【逐鹿天下】）、衍生牌等不在牌堆里的牌名。
-- 2026-12-14 用户实战反馈：大王也可以当延时锦囊（乐不思蜀、兵粮寸断、闪电……）使用。
-- 2026-12-15 用户裁定：大王不能当【无懈可击·国】。
local skill = fk.CreateSkill {
  name = "tj_joker_viewas&",
}

Fk:loadTranslationTable{
  ["tj_joker_viewas&"] = "王牌",
  [":tj_joker_viewas&"] = "你可以将【西汉秘宝】当牌堆中有的任意基本牌使用或打出；你可以将【古筝雷鬼】当牌堆中有的任意基本牌或锦囊牌（含延时锦囊）使用（基本牌亦可打出）。",
  ["#tj_joker_viewas"] = "王牌：选择牌名，再选择手里的一张大小王",
}

local function jokerKind(id)
  local name = Fk:getCardById(id, true).name
  if name == "xihan_treasure" then return 1 elseif name == "guzheng_thunder" then return 2 end
end

--- 牌堆里有的基本牌 / 锦囊牌名（按牌堆顺序去重）。big 为真时含锦囊（普通 + 延时）。
local EXCLUDED = { xihan_treasure = true, guzheng_thunder = true, heg__nullification = true }
local name_cache = {}
local function jokerNames(big)
  local key = big and "big" or "small"
  if name_cache[key] then return name_cache[key] end
  local names = {}
  local ok, deck = pcall(require, "packages.tujian.pkg.cards.deck")
  if ok and type(deck) == "table" then
    for _, spec in ipairs(deck) do
      local n = spec[1]
      if Fk.all_card_types[n] and not EXCLUDED[n] then
        local c = Fk:cloneCard(n)
        if c.type == Card.TypeBasic or (big and c.type == Card.TypeTrick) then
          table.insertIfNeed(names, n)
        end
      end
    end
  else
    names = Fk:getAllCardNames(big and "btd" or "b")
  end
  -- 基本牌排在前面，便于选择
  local basic = table.filter(names, function(n) return Fk:cloneCard(n).type == Card.TypeBasic end)
  local other = table.filter(names, function(n) return Fk:cloneCard(n).type ~= Card.TypeBasic end)
  names = table.connect(basic, other)
  name_cache[key] = names
  return names
end

skill:addEffect("viewas", {
  pattern = ".",
  prompt = "#tj_joker_viewas",
  interaction = function(self, player)
    local big = table.find(player:getCardIds("h"), function(id) return jokerKind(id) == 2 end)
    local all_names = jokerNames(big ~= nil)
    local names = player:getViewAsCardNames(skill.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = function(self, player, to_select, selected)
    if #selected > 0 or not table.contains(player:getCardIds("h"), to_select) then return false end
    local kind = jokerKind(to_select)
    if not kind or not self.interaction.data then return false end
    return kind == 2 or Fk:cloneCard(self.interaction.data).type == Card.TypeBasic
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = skill.name
    return card
  end,
  enabled_at_play = function(self, player)
    return table.find(player:getCardIds("h"), jokerKind) ~= nil
  end,
  enabled_at_response = function(self, player, response)
    -- 打出只可能是基本牌，由 pattern 再筛
    return table.find(player:getCardIds("h"), jokerKind) ~= nil
  end,
})

---------------------------------------------------------------------
-- AI
-- 响应（被要求出闪 / 桃 / 无懈 / 打出杀等）：何时响应由引擎决定（闪总出、桃救队友、无懈挡对己方不利的），
--   这里只挑牌名和用哪张王：基本牌优先用小王，留下大王。
-- 出牌阶段：逐个牌名模拟收益，扣掉「留着王当万能响应牌」的价值后仍为正才用。
---------------------------------------------------------------------
local JOKER_COST = 130 -- 留一张王的价值（约 2/3 点体力）

local function pickJoker(player, name)
  local small, big
  for _, id in ipairs(player:getCardIds("h")) do
    local k = jokerKind(id)
    if k == 1 and not small then small = id elseif k == 2 and not big then big = id end
  end
  if Fk:cloneCard(name).type == Card.TypeBasic then return small or big end
  return big
end

local function interactionChoices(ai)
  local spec = Fk.skills[skill.name]:interaction(ai.player)
  return spec and spec.choices or {}
end

-- 出牌阶段不考虑的牌名：只能响应的、离不开配合的
local PLAY_SKIP = { jink = true, nullification = true, analeptic = true }

skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0, -- 排在真牌之后考虑：有真牌能做的事就先用真牌
  think = function(self, ai)
    local player = ai.player
    local choices = interactionChoices(ai)
    if #choices == 0 then return nil end

    if ai.command ~= "PlayCard" then
      -- 响应：按弹窗第一个可用牌名（已按当前 pattern 过滤）
      for _, name in ipairs(choices) do
        local id = pickJoker(player, name)
        if id then return { { id }, {}, name }, 1 end
      end
      return nil
    end

    -- 出牌阶段
    -- 体力低（≤2 且受伤）时：只考虑当【桃】回血，否则把王留着当闪 / 桃保命。
    -- 体力健康时：不当【桃】，按模拟收益找最好的进攻 / 过牌用法。
    local low = player.hp <= 2 and player:isWounded()
    local jokers = table.filter(player:getCardIds("h"), jokerKind)
    local cost = JOKER_COST
    -- 只剩这一张王、手里又没有闪时，更舍不得用
    if #jokers == 1 and not table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "jink"
    end) then
      cost = cost + 60
    end
    local best, best_val = nil, 0
    for _, name in ipairs(choices) do
      local is_peach = Fk:cloneCard(name).trueName == "peach"
      if not PLAY_SKIP[name] and (is_peach == low) then
        local id = pickJoker(player, name)
        if id then
          local this_cost = is_peach and 60 or cost
          if jokerKind(id) == 2 then this_cost = this_cost + 40 end -- 大王更万能，能用小王就用小王
          ai:unSelectAllTargets()
          ai:unSelectAllCards()
          ai.handler:update("Interaction", "1", "update", name)
          ai:selectCard(id, true)
          local card = ai:getSelectedCard()
          if card then
            local n = 0
            for targets in self:searchTargetSelections(ai) do
              n = n + 1
              if n > 40 then break end
              local ok, v = pcall(ai.getBenefitOfEvents, ai, function(logic)
                logic:useCard { from = player, tos = targets, card = card }
              end)
              if ok and type(v) == "number" then
                v = v - this_cost
                if v > best_val then best, best_val = { { id }, table.simpleClone(targets), name }, v end
              end
            end
          end
        end
      end
    end
    ai:unSelectAllTargets()
    ai:unSelectAllCards()
    return best, best_val
  end,
})

skill.jokerNames = jokerNames -- 测试用
skill.JOKER_COST = JOKER_COST

return skill
