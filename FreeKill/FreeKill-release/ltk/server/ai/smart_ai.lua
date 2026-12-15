-- SPDX-License-Identifier: GPL-3.0-or-later

---@class SmartAI.Memory : { [string]: any }
---@field intentionScore table<SmartAI.Intention, number> 行动意向打分

---@class SmartAI: TrustAI, AIUtil
---@field public mem SmartAI.Memory @ 暂存某些值避免重复计算
local SmartAI = TrustAI:subclass("SmartAI")

local AIUtil = require 'ltk.server.ai.util'
SmartAI:include(AIUtil)

local AIGameLogic, AIGameEvent = require "ltk.server.ai.logic"
local AI = require "ltk.server.ai.strategies"

function SmartAI:initialize(player)
  TrustAI.initialize(self, player)
end

function SmartAI:makeReply()
  self.mem = setmetatable({}, { __mode = "k" })
  return TrustAI.makeReply(self)
end

--- 解析对整个策略的复用，技能和类型由spec指定
---@param spec AIReuseSpec
---@param stack any? 避免循环依赖
---@return AIStrategy?
local function resolveStrategyReuse(spec, stack)
  stack = stack or {}
  if stack[spec] then
    fk.qWarning("AI strategy reuse loop detected (=> %s)", spec._reuse_key)
    return nil
  end
  stack[spec] = true

  local skill = Fk.skills[spec._reuse_key]
  if not skill then return end
  local skel = skill:getSkeleton()
  if not skel then return end

  local resolved
  local reuse_tp = spec._reuse_type
  if not reuse_tp then
    fk.qWarning("reuse: no strategy type specified")
    stack[spec] = nil
    return nil
  end

  local list = skel.ai_strategies[reuse_tp] or Util.DummyTable
  resolved = list[1]
  if not resolved then
    fk.qWarning("reuse: failed to reuse %s (=>%s)", tostring(reuse_tp), spec._reuse_key)
    stack[spec] = nil
    return nil
  end

  local reuse = resolved --[[@as AIReuseSpec]]
  if reuse._reuse then
    resolved = resolveStrategyReuse(reuse, stack) --[[@as AIStrategy]]
    list[1] = resolved
  end

  stack[spec] = nil
  return resolved
end

--- 解析策略的某个字段的复用
---@param spec AIReuseSpec
---@param tp AIStrategy 类型
---@param key string 字段名
---@param stack any? 避免循环依赖
---@return any
local function resolveFieldReuseOfStrategy(spec, tp, key, stack)
  stack = stack or {}
  if stack[spec] then
    fk.qWarning("AI strategy reuse loop detected (=> %s)", spec._reuse_key)
    return nil
  end
  stack[spec] = true

  local skill = Fk.skills[spec._reuse_key]
  if not skill then return end
  local skel = skill:getSkeleton()
  if not skel then return end

  local resolved

  local list = skel.ai_strategies[tp] or Util.DummyTable
  if not list[1] then return end
  resolved = list[1][key]
  if not resolved then
    fk.qWarning("reuse: failed to reuse %s (=>%s)", tostring(tp), spec._reuse_key)
    stack[spec] = nil
    return nil
  end

  local reuse = resolved --[[@as AIReuseSpec]]
  if type(reuse) == "table" and reuse._reuse then
    resolved = resolveFieldReuseOfStrategy(reuse, tp, key, stack) --[[@as AIStrategy]]
    list[1][key] = resolved
  end

  stack[spec] = nil
  return resolved
end

--- 根据给定的类别、技能名，找到符合目前询问上下文的策略。
---
--- 如果有需要的话，会解析复用的策略/方法等。
---@generic T: AIStrategy
---@param tp T
---@param skill_name string
---@return T?
function SmartAI:findStrategyOfSkill(tp, skill_name)
  local skill = Fk.skills[skill_name]
  if not skill then return end
  local skel = skill:getSkeleton()
  if not skel then return end
  local list = skel.ai_strategies[tp] or Util.DummyTable

  local ret
  for i = #list, 1, -1 do
    local tmp = list[i] --[[@as AIReuseSpec]]
    local v
    if tmp._reuse then
      local t = resolveStrategyReuse(tmp)
      if t then
        v = t
        list[i] = t
      else
        table.remove(list, i)
      end
    else
      v = list[i]
    end

    if v and v:matchContext(self) then
      ret = v
      break
    end
  end
  if not ret then return nil end

  if ret._resolved then return ret end

  -- 确保找到的ret没有复用字段，可以直接拿来用了
  for k in pairs(ret) do
    local tmp = ret[k] --[[@as AIReuseSpec]]
    if type(tmp) == "table" and tmp._reuse then
      ret[k] = resolveFieldReuseOfStrategy(tmp, tp, k)
      -- 如果方法变成nil的话 会自动调这个class的默认方法的
    end
  end

  return ret
end

---@type table<string, SkillAI>
fk.ai_skills = {}

---@param key string
---@param spec? SkillAISpec
---@param inherit? string
function SmartAI.static:setSkillAI(key, spec, inherit)
  do return end
end

SmartAI:setSkillAI("__card_skill", {
  choose_targets = function(self, ai)
    -- local targets = ai:getEnabledTargets()
    local logic = AIGameLogic:new(ai)
    local estimate_val = self:getEstimatedBenefit(ai)
    local val_func = function(targets)
      logic.benefit = 0
      logic:useCard({
        from = ai.player,
        tos = targets,
        card = ai:getSelectedCard(),
      })
      if self._debug then
        verbose(1, "目前状况下，对[%s]的预测收益为%g", table.concat(table.map(targets, function(p)return tostring(p)end), "+"), logic.benefit)
      end
      return logic.benefit
    end
    local best_targets, best_val = nil, -100000
    for targets in self:searchTargetSelections(ai) do
      local val = val_func(targets)
      if (not best_targets) or (best_val < val) then
        best_targets, best_val = targets, val
      end
      -- if best_val > estimate_val then break end
    end
    return best_targets or {}, best_val
  end,

  think = function(self, ai)
  end,
})

function SmartAI.static:setCardSkillAI(key, spec, key2)
  do return end
end

SmartAI:setCardSkillAI("default_card_skill", {
  on_use = function(self, logic, effect)
    self.skill:onUse(logic, effect)
  end,
  on_effect = function(self, logic, effect)
    self.skill:onEffect(logic, effect)
  end,
})

---@type table<string, TriggerSkillAI>
fk.ai_trigger_skills = {}

function SmartAI.static:setTriggerSkillAI(key, spec)
  do return end
end

function SmartAI:handleAskForUseActiveSkill()
  local name = self.handler.skill_name

  local ai
  if self:currentSkill() then
    ai = self:findStrategyOfSkill(AI.ActiveStrategy, self:currentSkill().name)
  end
  if not ai then
    ai = self:findStrategyOfSkill(AI.ActiveStrategy, name)
  end
  if not ai then return "" end
  local _dbg_skill = ai.skill and ai.skill.name or "unknown"
  if self._debug then
    verbose(1, "正在询问技能：%s", _dbg_skill)
  end
  local ret, real_val = ai:makeReply(self)
  if self._debug then
    verbose(1, "%s: 思考结果是%s, 收益是%s", _dbg_skill, json.encode(ret), json.encode(real_val))
  end
  return ret, real_val
end

-- 出牌阶段AI的步骤是：
-- 1. 分析手中的手牌、技能按钮以及局势，判断出本次行动意向，目前设计的意向有：
--    进攻、防御、控制
-- 2. (TODO) 为可以点击的卡牌转化技确定要转化的牌名 然后将该单一牌名纳入下一步那种牌名的考虑内
-- 3. 将可用卡牌和技能按优先级排序，根据之前推测出的趋向，某些卡牌/技能的优先级会被修正
-- 4. 计算优先级最高的3个卡牌/技能的方案及其收益
--  * 收益值也会被意向值修正
--  * 如果都为负收益则顺延直到有3个正收益选项
--  * 如果依然全部为负收益则与直接点击取消键的收益进行权衡
-- 5. 返回收益最高者
--
-- 这个行动意向的设计是为了解决【杀】的收益必定大于【过河拆桥】导致ai喜欢先杀再拆的问题。
--
-- 推算的相关中间变量都保存在self.mem中，方便各种和ai相关的函数读取。
-- self.mem在每次思考最开始时自动清空。单独开class方便编辑器补全
--====================

---@alias SmartAI.Intention "attack"|"defense"|"control"

-- 考虑如何计算行动意向。
-- 由于可选行动会有很多，因此计算出的意向也不好直接摁死，采用为每种意向进行评分的机制。
-- 行动意向评分表保存在mem中。
--
-- 上文说了意向评分受可用技能（卡牌算技能）和局势影响，那么至少技能需要提供自身的功能倾向
-- 而局势判断可以先写死

function SmartAI:initIntentionScore()
  if self.mem.intentionScore then return end
  self.mem.intentionScore = {}
end

function SmartAI:handlePlayCard()
  local active_strategy_list = {} ---@type AI.ActiveStrategy[]
  do
    local skills = self:getEnabledSkills()
    local card_ids = self:getEnabledCards()
    local tmp = {}
    for _, id in ipairs(card_ids) do
      local cd = Fk:getCardById(id)
      tmp[cd.skill.name] = true
    end

    for sname in pairs(tmp) do
      local ai = self:findStrategyOfSkill(AI.CardSkillStrategy, sname)
      if ai then
        table.insert(active_strategy_list, ai)
      end
    end

    for _, sname in ipairs(skills) do
      local ai = self:findStrategyOfSkill(AI.ActiveStrategy, sname)
      if ai then
        table.insert(active_strategy_list, ai)
      end
    end
  end

  if self._debug then
    verbose(1, "======== %s: 开始计算出牌阶段 ========", tostring(self))
  end

  local best_ret, best_val = "", -1
  if self._debug then
    verbose(1, "目前的决策：直接取消(收益%g)", best_val)
  end
  for _, ai in fk.sorted_pairs(active_strategy_list, function(a) return a.use_priority end) do
    self:selectSkill(ai.skill_name, true)

    -- 干脆直接走handleActive的流程

    local ret, real_val = ai:makeReply(self) -- "", -10000 -- ai:think(self)
    if self._debug then
      verbose(1, "%s: 思考结果是%s, 收益是%s", ai.skill_name, json.encode(ret), json.encode(real_val))
    end
    real_val = real_val or -100000

    -- if ret and ret ~= "" then return ret end
    if best_val < real_val then
      if self._debug then
        verbose(1, "将决策%s换成更好的%s (收益%g => %g)", json.encode(best_ret), json.encode(ret), best_val, real_val)
      end
      best_ret, best_val = ret, real_val
    end
    self:unSelectAll()

    -- FIXME: 为了实现按优先级出牌，干脆只要收益为正就出
    if best_val >= 0 then
      if self._debug then
        verbose(1, "懒得推测了，得出决策%s", json.encode(best_ret))
      end
      return best_ret
    end
  end
  if self._debug then
    verbose(1, "推测出最佳决策是%s", json.encode(best_ret))
  end
  if best_ret and best_ret ~= "" then return best_ret end
  return ""
end

---------------------------------------------------------------------

-- 其他交互：不涉及面板而是基于弹窗式的交互
-- SkillAI里面每个command给个方法
-- ========================================

-- tujian patch: askToChooseCard（单张）的按技能策略。技能名取 data[4]（room 补丁加的），没有再从
-- prompt "#AskForChooseCard:目标::技能名" 解析。先找技能骨架上的 ChooseCardStrategy（think/choose_card 返回 id），
-- 再找 ChooseCardsStrategy（此时 ai.data 临时换成 askToChooseCards 的 poxi 形状，min = max = 1，返回 {id}）。
-- 返回的 id 必须在可选牌里，否则走旧逻辑；选到看不见的手牌时改为随机一张看不见的。
---@return integer[]?, table?, table?
function SmartAI:tjCardChosenCandidates(data)
  local target, flag = data[1], data[2]
  local cards_data, visible = {}, {}
  if type(flag) == "table" then
    for _, t in ipairs(flag.card_data or Util.DummyTable) do table.insert(cards_data, t) end
    for k, v in pairs(flag.visible_data or Util.DummyTable) do visible[k] = v end
  elseif type(flag) == "string" and target then
    local areas = { { "h", "$Hand", Player.Hand }, { "e", "$Equip", Player.Equip }, { "j", "$Judge", Player.Judge } }
    for _, a in ipairs(areas) do
      local ids = string.find(flag, a[1]) and target:getCardIds(a[3]) or {}
      if #ids > 0 then table.insert(cards_data, { a[2], ids }) end
      if a[1] == "h" then
        for _, id in ipairs(ids) do
          if not self.player:cardVisible(id, nil, true) then visible[tostring(id)] = false end
        end
      end
    end
  else
    return nil
  end
  local all = {}
  for _, t in ipairs(cards_data) do table.insertTable(all, t[2]) end
  return all, cards_data, visible
end

function SmartAI:tjHandleCardChosenBySkill(data)
  local target, prompt, skill_name = data[1], data[3], data[4]
  if not skill_name and type(prompt) == "string" then skill_name = prompt:split(":")[4] end
  if not skill_name or skill_name == "" then return nil end
  local all, cards_data, visible = self:tjCardChosenCandidates(data)
  if not all or #all == 0 then return nil end
  local id
  local ai = self:findStrategyOfSkill(AI.ChooseCardStrategy, skill_name)
  if ai then
    id = ai:makeReply(self)
  else
    ai = self:findStrategyOfSkill(AI.ChooseCardsStrategy, skill_name)
    if not ai then return nil end
    local old = self.data
    local vis = next(visible) and visible or nil
    self.data = { type = "AskForCardsChosen", data = cards_data, cancelable = false,
      extra_data = { to = target and target.id, min = 1, max = 1, skillName = skill_name, prompt = prompt,
        visible_data = vis } }
    local ok, ret = pcall(self.tjChooseCardsBySkill, self, cards_data, self.data.extra_data, false)
    self.data = old
    if not ok then error(ret) end
    id = type(ret) == "table" and ret[1] or nil
  end
  if type(id) ~= "number" or not table.contains(all, id) then return nil end
  if visible[tostring(id)] == false then
    local hidden = table.filter(all, function(cid) return visible[tostring(cid)] == false end)
    if type(data[2]) == "string" then return -1 end -- room 会把 -1 换成随机一张手牌
    id = table.random(hidden)
  end
  return id
end


function SmartAI:handleAskForCardChosen(data)
  local target, card_data, prompt = table.unpack(data)
  -- tujian patch: 先试按技能策略；没有或不合法时照旧
  local tj = self:tjHandleCardChosenBySkill(data)
  if tj then return tj end
  -- tujian patch: 根目录引擎的 askToChooseCard 在 flag 是表且没给 prompt 时 prompt 为 nil（freekill-core 会补 "$ChooseCard"）
  local reason = type(prompt) == "string" and prompt:split(":")[4] or nil
  local ai = self:findStrategyOfSkill(AI.CardChosenStrategy, reason)
  if ai then
    if self._debug then
      verbose(1, "正在询问技能：%s, %s", ai.skill_name, prompt)
    end
    local ret, real_val = ai:makeReply(self)
    if self._debug then
      verbose(1, "%s: 思考结果是%s, 收益是%s", ai.skill_name, json.encode(ret), real_val)
    end
    return ret
  end
end

-- tujian patch: askToChooseCards 的按技能策略。策略：Fk.Ltk.AI.newChooseCardsStrategy{ choose_cards = function(self, ai) ... end }
-- （think 同义）。ai.data = { type = "AskForCardsChosen", data = { {区域名, ids}, ... },
-- extra_data = { to = 目标id, min, max, skillName, prompt, pattern, visible_data }, cancelable }。
-- 返回 ids, 收益；返回 {} 表示不选（可取消时即取消）；返回 nil 或不合法的答复 => 走引擎默认。
-- visible_data[tostring(id)] == false 的牌是看不见的手牌（id 已打乱），只能当随机一张用。
---@return integer[]?
function SmartAI:tjChooseCardsBySkill(poxi_data, extra_data, cancelable)
  local ai = self:findStrategyOfSkill(AI.ChooseCardsStrategy, extra_data.skillName)
  if not ai then return nil end
  local ret = ai:makeReply(self)
  if type(ret) ~= "table" then return nil end
  local all, picked = {}, {}
  for _, pile in ipairs(poxi_data or Util.DummyTable) do
    for _, id in ipairs(pile[2] or Util.DummyTable) do all[id] = true end
  end
  for _, id in ipairs(ret) do
    if not all[id] then return nil end
    table.insertIfNeed(picked, id)
  end
  local min, max = extra_data.min or 0, extra_data.max or #picked
  if #picked == 0 and cancelable then return {} end
  if #picked < min or #picked > max then return nil end
  return picked
end

-- tujian patch: 根目录引擎原本没有 handleAskForPoxi，按 freekill-core 移植（含上面的按技能策略）
function SmartAI:handleAskForPoxi(data)
  local poxi_type, poxi_data, extra_data, cancelable = data.type, data.data, data.extra_data, data.cancelable
  -- tujian patch: room:askToChooseCards 走的是 poxi "AskForCardsChosen"，按 poxi_type 找不到发起技能的策略。
  -- 先在发起技能（extra_data.skillName）的骨架上找 ChooseCardsStrategy；没有或答复不合法时照旧往下走。
  if poxi_type == "AskForCardsChosen" and type(extra_data) == "table" and extra_data.skillName then
    local ret = self:tjChooseCardsBySkill(poxi_data, extra_data, cancelable)
    if ret then return ret end
  end
  local ai = self:findStrategyOfSkill(AI.PoxiStrategy, poxi_type)
  if ai then
    if self._debug then
      verbose(1, "正在询问技能：%s, poxi_type：%s", ai.skill_name, poxi_type)
    end
    local ret, real_val = ai:makeReply(self)
    if self._debug then
      verbose(1, "%s: 思考结果是%s, 收益是%s", ai.skill_name, json.encode(ret), real_val)
    end
    return ret
  end
end


function SmartAI:handleAskForSkillInvoke(data)
  local skillName, prompt = data[1], data[2]
  local ai = self:findStrategyOfSkill(AI.InvokeStrategy, skillName)
  if ai then
    if self._debug then
      verbose(1, "正在询问技能：%s, %s", skillName, prompt)
    end
    local ret = ai:makeReply(self)
    if self._debug then
      verbose(1, "%s: 思考结果是%s", skillName, json.encode(ret))
    end
    return ret and "1" or ""
  else
    return ""
  end
end

function SmartAI:handleAskForChoice(data)
  local choices, allChoices, skillName, prompt = table.unpack(data)
  local ai = self:findStrategyOfSkill(AI.ChoiceStrategy, skillName)
  if ai then
    if self._debug then
      verbose(1, "正在询问技能：%s, 可选选项列表：%s", ai.skill_name, table.concat(choices, "+"))
    end
    local ret, real_val = ai:makeReply(self)
    if self._debug then
      verbose(1, "%s: 思考结果是%s, 收益是%s", ai.skill_name, json.encode(ret), real_val)
    end
    return ret or choices[1]
  else
    return choices[1]
  end
end

-- tujian patch: 根目录引擎原本没有 handleAskForChoices（askToChoices 的 ChoicesStrategy 全被忽略），按 freekill-core 移植
function SmartAI:handleAskForChoices(data)
  local choices, allChoices, minNum, maxNum, skillName, prompt = data[1], data[2], data[3][1], data[3][2], data[5], data[6]
  local ai = self:findStrategyOfSkill(AI.ChoicesStrategy, skillName)
  if ai then
    if self._debug then
      verbose(1, "正在询问技能：%s, 可选选项列表：%s, 最小选项数%s, 最大选项数%s", ai.skill_name, table.concat(choices, "+"), minNum, maxNum)
    end
    local ret, real_val = ai:makeReply(self)
    if self._debug then
      verbose(1, "%s: 思考结果是%s, 收益是%s", ai.skill_name, json.encode(ret), real_val)
    end
    return ret
  end
end

-- tujian patch: room:askToChooseCardsAndChoice 的按技能策略（以前没有处理函数，电脑一律取消 =>
-- 随机选 min 张 + default_choice）。ai.data = { cards, choices, cancel_choices, min, max, disabled,
-- filter_skel, extra_data, prompt, skill_name }。策略 newChooseCardsAndChoiceStrategy：
-- think 返回 { cards = ids, choice = 选项 }；或 choose_cards(ai) -> ids 加 choose_choice(ai, cards) -> 选项。
-- 校验：选项在 cancel_choices 里 => 不带牌；在 choices 里 => 牌在可选牌中、张数在 [min, max]、
-- 非第一项时过 filter_skel 的 choiceFilter。不合法 => 照旧（取消）。
function SmartAI:handleAskForCardsAndChoice(data)
  if type(data) ~= "table" or not data.skill_name then return nil end
  local ai = self:findStrategyOfSkill(AI.ChooseCardsAndChoiceStrategy, data.skill_name)
  if not ai then return nil end
  local ret = ai:makeReply(self)
  if type(ret) ~= "table" then
    local cards = ai:chooseCards(self)
    if type(cards) ~= "table" then cards = {} end
    local choice = ai:chooseChoice(self, cards)
    if not choice then return nil end
    ret = { cards = cards, choice = choice }
  end
  local cards, choice = ret.cards or {}, ret.choice
  if type(choice) ~= "string" or type(cards) ~= "table" then return nil end
  if table.contains(data.cancel_choices or Util.DummyTable, choice) then
    return { cards = {}, choice = choice }
  end
  local idx = table.indexOf(data.choices or Util.DummyTable, choice)
  if idx < 1 then return nil end
  local picked = {}
  for _, id in ipairs(cards) do
    if not table.contains(data.cards or Util.DummyTable, id) or table.contains(data.disabled or Util.DummyTable, id) then
      return nil
    end
    table.insertIfNeed(picked, id)
  end
  if #picked < (data.min or 1) or #picked > (data.max or 1) then return nil end
  if idx > 1 and data.filter_skel and data.filter_skel ~= "" then
    local skel = Fk.skill_skels[data.filter_skel]
    local fn = skel and skel.extra and skel.extra.choiceFilter
    if fn and not fn(picked, choice, data.extra_data) then return nil end
  end
  return { cards = picked, choice = choice }
end

-- tujian patch: askToCustomDialog 的按技能策略，目前只处理 U.askForChooseCardNames（ChooseCardNamesBox）。
-- 以前没有处理函数，电脑一律取消（不可取消时 askForChooseCardNames 随机选）。策略见
-- strategies/choose_card_names.lua：返回牌名数组；{} 且可取消 => 取消；nil 或不合法 => 照旧（取消）。
function SmartAI:handleCustomDialog(data)
  if type(data) ~= "table" or not data.skill_name then return nil end
  local comp = data.component
  local url = type(comp) == "table" and comp.url
  if type(url) ~= "string" or not url:find("ChooseCardNamesBox.qml", 1, true) then return nil end
  local prop = comp.model and comp.model.prop
  if type(prop) ~= "table" then return nil end
  local ai = self:findStrategyOfSkill(AI.ChooseCardNamesStrategy, data.skill_name)
  if not ai then return nil end
  local ret = ai:makeReply(self)
  if type(ret) ~= "table" then return nil end
  if #ret == 0 then return prop.cancelable and "" or nil end
  local picked = {}
  for _, n in ipairs(ret) do
    if not table.contains(prop.choices or Util.DummyTable, n) then return nil end
    if table.contains(picked, n) and not prop.repeatable then return nil end
    table.insert(picked, n)
  end
  if #picked < (prop.minNum or 1) or #picked > (prop.maxNum or 1) then return nil end
  return picked
end

---------------------------------------------------------------------
-- tujian patch: 让转化技（viewas）也能用来响应：闪、桃（含濒死求桃）、无懈可击、打出牌、其他 askToUseCard。
-- 只在手里没有能直接用的真牌时才考虑（真牌的处理和以前完全一样）。
-- 有 ActiveStrategy 的技能先问策略：返回 { 子牌ids, 目标[], 弹窗值 } 且面板确认合法就用它；
-- 返回 false 表示「这次不用」；返回 nil（或答复不合法）就退回默认方案：
-- 按 keep_value 从低到高逐张加子牌（装备区的牌最后考虑），直到确定键可按；有牌名弹窗的逐个试弹窗值。
-- 带二级选择（sub_data）的技能不处理。
---------------------------------------------------------------------

-- tujian patch: 默认选子牌时的估值（越小越先用）
local function tjSubcardValue(self, id)
  local v = self:getCardValue(id, "keep_value") or 0
  if self.room:getCardArea(id) == Card.PlayerEquip then v = v + 1000 end
  return v
end

-- tujian patch: 当前技能的弹窗规格（setupInteraction 之后的场景物件）
local function tjInteractionSpec(self)
  local items = self.handler.scene:getAllItems("Interaction")
  local item = items and items["1"]
  return item and item.spec
end

-- tujian patch: 已按下技能按钮时，当前选择能否直接确定（转化出了牌且确定键可按）
local function tjOK(self)
  return self:getSelectedCard() ~= nil and self:okButtonEnabled()
end

-- tujian patch: 可选牌按估值从小到大排
local function tjSortedEnabledCards(self)
  -- 默认方案只用自己的牌（不碰展开的公共/他人牌堆）
  local cards = table.filter(self:getEnabledCards(), function(id)
    return self.room:getCardOwner(id) == self.player
  end)
  local vals = {}
  for _, id in ipairs(cards) do vals[id] = tjSubcardValue(self, id) end
  table.sort(cards, function(a, b)
    if vals[a] ~= vals[b] then return vals[a] < vals[b] end
    return a < b
  end)
  return cards
end

-- tujian patch: 「先选牌后定牌名」(interaction_helper / ToBeDecided，如镇胆) 的技能。
-- 这类技能在面板上选满子牌时 refresh_interaction 要用 ClientInstance（服务器上没有，会报错），
-- 所以不在面板上选牌，改为手算：试子牌和候选牌名，用面板自己的 cardFeasible 校验转化出的牌。只处理无目标的响应。
local function tjIsTBD(self, skill)
  if not (skill.interaction and skill.interaction_helper) then return false end
  local spec = tjInteractionSpec(self)
  return spec == nil or spec.type == "ToBeDecided"
end

local function tjTBDReply(self, skill, subcards, names)
  for _, name in ipairs(names) do
    skill.interaction.data = name
    local c = skill:viewAs(self.player, subcards)
    if c and self.handler.cardFeasible and self.handler:cardFeasible(c) then
      return { card = { skill = skill.name, subcards = subcards }, targets = {}, interaction_data = name }
    end
  end
  skill.interaction.data = nil
end

local function tjHelperNames(self, skill, subcards)
  local ok, spec = pcall(skill.interaction_helper, skill, self.player, subcards)
  if ok and type(spec) == "table" and type(spec.choices) == "table" then return spec.choices end
  return Util.DummyTable
end

local function tjDefaultTBD(self, skill)
  local vs = skill:filterPattern(self.player, nil, {})
  if vs and (vs.min_num or 1) == 0 then
    local r = tjTBDReply(self, skill, {}, tjHelperNames(self, skill, {}))
    if r then return r end
  end
  for _, id in ipairs(tjSortedEnabledCards(self)) do
    local r = tjTBDReply(self, skill, { id }, tjHelperNames(self, skill, { id }))
    if r then return r end
  end
end

-- tujian patch: 默认方案（非 ToBeDecided）。技能按钮已按下；成功时面板停在 accept 为真的状态，返回 true
local function tjDefaultSubcards(self, skill, accept)
  local spec = tjInteractionSpec(self)
  local choices = { false }
  if spec and type(spec.choices) == "table" and #spec.choices > 0 then
    choices = spec.choices
  end
  for _, choice in ipairs(choices) do
    if choice then self.handler:update("Interaction", "1", "update", choice) end
    for _ = 1, 8 do
      if accept(self) then return true end
      local cards = tjSortedEnabledCards(self)
      if #cards == 0 then break end
      self:selectCard(cards[1], true)
    end
    if accept(self) then return true end
    self:unSelectAllCards()
  end
  return false
end

-- tujian patch: 按当前面板组答复
local function tjReplyOfPanel(self, skill)
  return {
    card = { skill = skill.name, subcards = self:getSelectedCards() },
    targets = table.map(self:getSelectedTargets(), Util.IdMapper),
    interaction_data = skill.interaction and skill.interaction.data,
  }
end

-- tujian patch: 在面板上重放策略的答复，合法就返回答复
local function tjReplayStrategy(self, skill, r)
  self:unSelectAll()
  self:selectSkill(skill.name, true)
  if tjIsTBD(self, skill) then
    if r[3] == nil or #(r[2] or Util.DummyTable) > 0 then return nil end
    return tjTBDReply(self, skill, r[1] or {}, { r[3] })
  end
  if r[3] ~= nil and skill.interaction then
    self.handler:update("Interaction", "1", "update", r[3])
  end
  for _, id in ipairs(r[1] or Util.DummyTable) do self:selectCard(id, true) end
  for _, p in ipairs(r[2] or Util.DummyTable) do self:selectTarget(p, true) end
  if tjOK(self) then return tjReplyOfPanel(self, skill) end
end

--- tujian patch: 找一个能用于当前询问的转化技答复。
---@param opts? { need_benefit?: boolean, no_strategy_only?: boolean }
--- need_benefit：普通 askToUseCard 用，默认方案要遍历目标算收益，收益 > 0 才用；
--- no_strategy_only：只考虑没有 ActiveStrategy 的技能（有策略的已在通用流程里问过）。
---@return table? @ 答复（ReplyFormatActive）
function SmartAI:tjViewAsResponse(opts)
  opts = opts or Util.DummyTable
  if not self:isInDashboard() then return nil end
  -- 测试进程的假客户端在场却没有 current_request_handler 时，canUseOrResponseInCurrent 会报错；真服务器没有
  -- ClientInstance，不受影响。这种环境下不试（tujian 的 test_ai_games.lua 会在思考时藏起假客户端）。
  if ClientInstance and not ClientInstance.current_request_handler then return nil end
  local names = {}
  for _, sname in ipairs(self:getEnabledSkills()) do
    local s = Fk.skills[sname]
    if s and s:isInstanceOf(ViewAsSkill) and not s.sub_data then
      table.insert(names, sname)
    end
  end
  table.sort(names)

  for _, sname in ipairs(names) do
    local skill = Fk.skills[sname] --[[@as ViewAsSkill]]
    local strat = self:findStrategyOfSkill(AI.ActiveStrategy, sname)
    local declined = false
    if strat and not opts.no_strategy_only then
      self:unSelectAll()
      self:selectSkill(sname, true)
      local r = strat:think(self)
      if r == false then
        declined = true
      elseif type(r) == "table" then
        local reply = tjReplayStrategy(self, skill, r)
        if reply then
          self:unSelectAll()
          return reply
        end
      end
    end
    if not declined and not (strat and opts.no_strategy_only) then
      self:unSelectAll()
      self:selectSkill(sname, true)
      if tjIsTBD(self, skill) then
        if not opts.need_benefit then
          local reply = tjDefaultTBD(self, skill)
          if reply then
            self:unSelectAll()
            return reply
          end
        end
      elseif not opts.need_benefit then
        if tjDefaultSubcards(self, skill, tjOK) then
          local reply = tjReplyOfPanel(self, skill)
          self:unSelectAll()
          return reply
        end
      else
        local accept = function(ai)
          return ai:getSelectedCard() ~= nil and (ai:okButtonEnabled() or ai:hasEnabledTarget())
        end
        if tjDefaultSubcards(self, skill, accept) then
          local card = self:getSelectedCard()
          local best, best_val = nil, 0
          -- 只评估有目标的用法（无目标的牌在这里不默认使用）
          for targets in AI.ActiveStrategy.searchTargetSelections(nil, self) do
            if #targets > 0 then
              local v = self:getBenefitOfEvents(function(logic)
                logic:useCard { from = self.player, tos = targets, card = card }
              end)
              for _, id in ipairs(self:getSelectedCards()) do v = v - 30 - tjSubcardValue(self, id) / 10 end
              if v > best_val then
                best_val = v
                best = tjReplyOfPanel(self, skill)
              end
            end
          end
          if best then
            self:unSelectAll()
            return best
          end
        end
      end
    end
    self:unSelectAll()
  end
  return nil
end

function SmartAI:handleAskForResponseCard(data)
  -- tujian patch: 有真牌时照旧（托管 AI：打出第一张）；没有真牌时试转化技
  if #self:getEnabledCards() > 0 then
    return TrustAI.handleAskForResponseCard(self, data)
  end
  return self:tjViewAsResponse() or ""
end

function SmartAI:handleAskForUseCard(data)
  local card_ids = self:getEnabledCards()
  local skill_name, pattern, prompt = data[1], data[2], data[3]
  if pattern == "jink" then
    for _, id in ipairs(card_ids) do
      self:selectCard(id, true) -- 默认按下卡牌后直接可确定 懒得管了
      return self:doOKButton()
    end
    -- tujian patch: 没有真闪时试转化技
    local vs = self:tjViewAsResponse()
    if vs then return vs end
  elseif pattern == "nullification" then
    local from, to, card
    if data[5] and data[5].effectFrom then
      if data[5].effectFrom then
        from = self.room:getPlayerById(data[5].effectFrom)
      end
      if data[5].effectCardId then
        card = Fk:getCardById(data[5].effectCardId)
      end
    end
    to = prompt:startsWith("#AskForNullificationWithoutTo") and prompt:split(":")[2] or prompt:split(":")[3]
    if to then
      to = self.room:getPlayerById(tonumber(to))
    end
    if from and to and card then
      -- tujian patch: 模拟锦囊效果可能报错（如过河拆桥模拟里 throwCard 的 "false owner" 断言）。
      -- 以前报错 = 整个答复作废 = 不无懈；现在同样当作不无懈，只是不再记 critical。
      local ok, benefit = pcall(self.getBenefitOfEvents, self, function(logic)
        logic:useCard{
          from = from,
          tos = { to },
          card = card,
        }
      end)
      if not ok then benefit = 0 end
      if benefit < 0 then
        for _, id in ipairs(card_ids) do
          self:selectCard(id, true)
          return self:doOKButton()
        end
        -- tujian patch: 没有真无懈时试转化技
        local vs = self:tjViewAsResponse()
        if vs then return vs end
      end
    else
      if to and self:isFriend(to) then
        for _, id in ipairs(card_ids) do
          self:selectCard(id, true)
          return self:doOKButton()
        end
        -- tujian patch: 没有真无懈时试转化技
        local vs = self:tjViewAsResponse()
        if vs then return vs end
      end
    end
    return ""
  elseif pattern:startsWith("peach") then
    local to = prompt:startsWith("#AskForPeachesSelf") and self.player.id or prompt:split(":")[2]
    if to then
      to = self.room:getPlayerById(tonumber(to))
      if self:isFriend(to) then
        for _, cd in ipairs(card_ids) do
          self:selectCard(cd, true)
          return self:doOKButton()
        end
        -- tujian patch: 没有真桃时试转化技
        local vs = self:tjViewAsResponse()
        if vs then return vs end
      end
    end
    return ""
  end

  local skill_ai_list = {}
  for _, id in ipairs(card_ids) do
    local cd = Fk:getCardById(id)
    local ai = fk.ai_skills[cd.skill.name]
    if ai then
      table.insertIfNeed(skill_ai_list, ai)
    end
  end
  for _, sname in ipairs(self:getEnabledSkills()) do
    local ai = fk.ai_skills[sname]
    if ai then
      table.insertIfNeed(skill_ai_list, ai)
    end
  end
  if self._debug then
    verbose(1, "======== %s: 开始计算出牌阶段 ========", tostring(self))
    verbose(1, "待选技能：[%s]", table.concat(table.map(skill_ai_list, function(ai) return ai.skill.name end), ", "))
  end

  local value_func = function(ai)
    if not ai then return -500 end
    local val = ai:getEstimatedBenefit(self)
    return val or 0
  end

  local best_ret, best_val = "", -100000
  for _, ai, val in fk.sorted_pairs(skill_ai_list, value_func) do
    if self._debug then
      verbose(1, "[*] 考虑 %s (预估收益%g)", ai.skill.name, val)
    end
    self:selectSkill(ai.skill.name, true)
    local ret, real_val = ai:think(self)
    if self._debug then
      verbose(1, "%s: 思考结果是%s, 收益是%s", ai.skill.name, json.encode(ret), json.encode(real_val))
    end
    real_val = real_val or -100000
    -- if ret and ret ~= "" then return ret end
    if best_val < real_val then
      if self._debug then
        verbose(1, "将决策%s换成更好的%s (收益%g => %g)", json.encode(best_ret), json.encode(ret), best_val, real_val)
      end
      best_ret, best_val = ret, real_val
    end
    self:unSelectAll()
  end
  if self._debug then
    verbose(1, "推测出最佳决策是%s", json.encode(best_ret))
  end
  if best_ret and best_ret ~= "" then return best_ret end
  -- tujian patch: 没有可用真牌、策略也没给答复时，试没挂策略的转化技（按收益，> 0 才用）
  if #card_ids == 0 then
    local vs = self:tjViewAsResponse { need_benefit = true, no_strategy_only = true }
    if vs then return vs end
  end
  return ""
end

-- 敌友判断相关。
-- 目前才开始，做个明身份打牌的就行了。
--========================================

---@param target ServerPlayer
function SmartAI:isFriend(target)
  return self.player:isFriend(target)
end

---@param target ServerPlayer
function SmartAI:isEnemy(target)
  return not self.player:isFriend(target)
end

-- 排序相关函数。
-- 众所周知AI要排序，再选出尽可能最佳的选项。
-- 这里提供了常见的完整排序和效率更高的不完整排序。
--=================================================

-- sorted_pairs 见 core/util.lua

---@param tab ServerPlayer[]
---@param key "hp"|"handcard"|"handcard_defense"|"value"|"taunt"|"defense"|"threat"
---@param reverse boolean?
function SmartAI:sortPlayers(tab, key, reverse)
end

---@param card integer|Card
---@param key "keep_value"|"use_value"|nil
---@return number
function SmartAI:getCardValue(card, key)
  if type(card) == "number" then
    card = Fk:getCardById(card)
  end
  ---@cast card -integer

  local strategy = self:findStrategyOfSkill(AI.CardSkillStrategy, card.skill.name)
  local ret = 0
  if strategy then
    -- TODO: 可能可以是function
    ret = strategy.keep_value
  end

  -- TODO: 可能可以类似状态技一样给Room挂点状态技性质策略
  -- TODO: 这样那些策略会影响某些卡的keep value

  return ret
end

-- 将卡牌id数组按照某种估值方针从小到大原地排序
---@param tab integer[]
---@param key "keep_value"|"use_value"|"use_priority"
---@param reverse boolean? 是否反过来排序（从大到小）
function SmartAI:sortCards(tab, key, reverse)
  -- value_tab是必须的，因为table.sort每轮比较时都会调用一次fun(a,b)
  -- 太阳神卡慢的点之一就是没有提前计算出结果
  local value_tab = {}
  for _, id in ipairs(tab) do
    if key == "keep_value" then
      value_tab[id] = self:getCardValue(id)
    end
  end

  table.sort(tab, function(a, b)
    local va, vb = value_tab[a], value_tab[b]
    if reverse then
      return va > vb
    else
      return va < vb
    end
  end)
end

-- 基于事件的收益推理；内置事件
--=================================================

--- 传一个函数，函数里面模拟操作，返回一系列模拟操作后的收益
---@param fn fun(logic: AIGameLogic) 此函数放置想要的事件
function SmartAI:getBenefitOfEvents(fn)
  local logic = AIGameLogic:new(self)
  fn(logic)
  return logic.benefit
end

---------------------------------------------------------------------

-- 封装一些简单策略
-- ========================================

---@class AIAskToChooseCardsParams
---@field cards integer[] @ 被选择的牌
---@field skill_name string @ 请求发动的技能名
---@field data table @ 用moveCardTo的参数表示这些牌即将被用来做什么操作

--- 选牌
---@param params AIAskToChooseCardsParams @ 各种变量
---@return integer[], integer @ 返回本次选牌收益最大的一种情况，选择的卡牌和收益
function SmartAI:askToChooseCards(params)
  local skill_name, data = params.skill_name, params.data
  data.min = data.min or 1
  data.max = data.max or data.min
  local cards = table.simpleClone(params.cards)
  local ret, benefit = { }, -100000
  for _ = data.max, 1, -1 do
    local tmp_id, tmp_benefit = -1, -100000
    for _, id in ipairs(cards) do
      local v = self:getBenefitOfEvents(function(logic)
        logic:moveCardTo(id, data.toArea, data.target, data.reason, skill_name, nil, false, data.proposer)
      end)
      if v > tmp_benefit then
        tmp_id, tmp_benefit = id, v
      end
    end
    table.insertIfNeed(ret, tmp_id)
    benefit = benefit + tmp_benefit
    table.removeOne(cards, tmp_id)
  end
  return ret, benefit
end

---@class AIAskToChoosePlayersParams
---@field benefit_func function @ 计算选这些角色收益的函数
---@field basic_benefit integer? @ 基础收益，默认为0（如“突袭”的基础收益是放弃摸牌）

--- 选角色
---@param params AIAskToChoosePlayersParams @ 各种变量
---@return ServerPlayer[], integer @ 返回本次选角色收益最大的一种情况，选择的角色和收益
function SmartAI:askToChoosePlayers(params)
  params.skill_name = params.skill_name or ""
  if params.cancelable then
    params.min_num = 0
  else
    params.min_num = params.min_num or 1
  end
  params.max_num = params.max_num or params.min_num
  local players = table.simpleClone(params.targets or self:getEnabledTargets())
  local benefits = table.map(players, function(p)
    return { p, self:getBenefitOfEvents(function(logic)
      params.benefit_func(logic, p)
    end) }
  end)
  local total_benefit = params.basic_benefit or 0
  local targets = {}
  table.sort(benefits, function(a, b) return a[2] > b[2] end)
  for i, benefit in ipairs(benefits) do
    local p, val = table.unpack(benefit)
    if val < 0 and i > params.min_num then break end
    table.insert(targets, p)
    total_benefit = total_benefit + val
    if i == params.max_num then break end
  end
  if #targets == 0 then return {}, 0 end
  return targets, total_benefit
end

-- tujian patch: SmartAI:needHelp 按 freekill-core 移植（图鉴技能 AI 用到）
-- 局势分析
--========================================

-- AI需要“帮助”某玩家的程度
---@param target ServerPlayer
---@param key string?
---@return number
function SmartAI:needHelp(target, key)
  local keys = { "hp", "h", "e" }
  if key then
    keys = string.split(key, "|")
  end
  local n = 0
  if table.contains(keys, "hp") then
    n = n + 200 * (target.maxHp - target.hp - target.shield)
  end
  if table.contains(keys, "h") then
    for _, id in ipairs(target:getCardIds("h")) do
      n = n + target.ai:getCardValue(id)
    end
  end
  if table.contains(keys, "e") then
    for _, id in ipairs(target:getCardIds("e")) do
      n = n + target.ai:getCardValue(id)
    end
  end
  if self.player:isEnemy(target) then
    n = -n
  end
  return n
end

return SmartAI
