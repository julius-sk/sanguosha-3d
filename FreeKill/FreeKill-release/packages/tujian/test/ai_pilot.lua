-- 试写 AI 的样板（只在测试里加载，不改技能文件）：给四个 part00 技能挂 AI，验证 docs/ai-guide.md 里的模板能用。
--   SGS4V4_TEST_EXTRA=tujian timeout 290 python -u packages/sgs4v4/test/luarun.py packages/tujian/test/test_ai_games.lua \
--     tj166__guanning,tj012__xingcaoren,tj150__xujing 6 900000 0 packages/tujian/test/ai_pilot.lua
-- 正式写进技能文件时，把 `local X = Fk.skills["名"]:getSkeleton()` 换成文件里的骨架变量（如 tj166__xiuwen），
-- 把 X:addAI(...) 放在 `return 骨架` 之前即可。
local AI = Fk.Ltk.AI

local function skel(name)
  local s = Fk.skills[name]
  assert(s, "skill not loaded: " .. name)
  return s:getSkeleton()
end

-- 1. 修文（触发技，默认 on_cost 询问是否发动）：InvokeStrategy，think 返回 true 即发动
skel("tj166__xiuwen"):addAI(AI.newInvokeStrategy {
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      logic:drawCards(ai.player, 1, self.skill_name)
    end) > 0
  end,
})

-- 2. 才瑕（on_cost 里 room:askToChoice）：askToChoice 实际走 AskForChoices，所以要用 ChoicesStrategy，返回字符串数组
skel("tj150__caixia"):addAI(AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1] -- 可选项，如 {"1","2",...,"5","Cancel"}
    -- 摸得越多、失效越久：手牌少时多摸，手牌多时少摸
    local want = math.max(1, 4 - ai.player:getHandcardNum())
    local best
    for _, c in ipairs(choices) do
      local n = tonumber(c)
      if n and n <= want then best = c end
    end
    return { best or choices[1] }, 1
  end,
})

-- 3. 龙诵（on_cost 里 room:askToChooseCardsAndPlayers，可选 0~1 张红牌 + 1 名其他角色）：
--    ChooseCardsAndPlayersStrategy。choose_cards 返回 nil = 取消；不给牌（改为获得）要返回 {}，不能返回 nil。
--    两个函数都要返回数字收益（引擎会把两者相乘）。
local function longsongPlan(ai)
  if ai.mem.longsong ~= nil then return ai.mem.longsong end
  local player, plan, best = ai.player, false, 0
  local reds = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).color == Card.Red end)
  ai:sortCards(reds, "keep_value")
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isEnemy(p) then
      local theirs = table.filter(p:getCardIds("he"), function(id) return Fk:getCardById(id).color == Card.Red end)
      if #theirs > 0 then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:obtainCard(player, theirs[1], false, fk.ReasonPrey, player, "tj166__longsong")
        end)
        if v > best then plan, best = { p, {} }, v end
      end
    elseif #reds > 0 then
      local v = ai:getBenefitOfEvents(function(logic)
        logic:obtainCard(p, reds[1], false, fk.ReasonGive, player, "tj166__longsong")
      end)
      if v > best then plan, best = { p, { reds[1] } }, v end
    end
  end
  ai.mem.longsong = plan
  return plan
end
skel("tj166__longsong"):addAI(AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = longsongPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = longsongPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

-- 4. 砺锋（转化技 + 牌名弹窗 interaction）：ActiveStrategy。出牌阶段只考虑当【杀】用。
--    顺序：先设弹窗值（handler:update("Interaction", "1", "update", 牌名)，会清空已选牌），再选牌，再遍历目标。
--    返回 { 子牌, 目标, 弹窗值 }, 收益。
skel("tj012__lifeng"):addAI(AI.newActiveStrategy {
  think = function(self, ai)
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not (spec and table.contains(spec.choices or {}, "slash")) then return end
    ai.handler:update("Interaction", "1", "update", "slash")
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local best_ret, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best_ret, best_val = { { id }, targets, "slash" }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best_ret, best_val
  end,
})
