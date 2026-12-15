-- 「乱打」电脑：让电脑在对局里主动尝试图鉴包（tj 开头）的技能和自制牌，选择全部随机但合法。
-- 原因：新月杀的电脑只会用写了 AI 策略的技能；图鉴技能都没有 AI 策略，普通对局里几乎从不发动，
-- 所以只靠普通 AI 对局查不出图鉴技能的报错。用法：在测试文件里 dofile 本文件，返回的表可读统计。
--   local CH = dofile "packages/tujian/test/chaos_ai.lua"
-- 统计：CH.tried[名] / CH.done[名]。名 = 技能或牌名（主动用的）；名 .. "?" = 图鉴技能发起的询问
-- （选项、选人、选牌、弃牌、视为使用、用牌）被乱打接管的次数 / 实际给出非取消回复的次数。
local CH = { tried = {}, done = {} }

local function isTj(name)
  return type(name) == "string" and (name:find("^tj") ~= nil or name:find("^#tj") ~= nil)
end

local function count(name, used)
  CH.tried[name] = (CH.tried[name] or 0) + 1
  if used then CH.done[name] = (CH.done[name] or 0) + 1 end
end
local function markUsed(name)
  CH.done[name] = (CH.done[name] or 0) + 1
end

-- 可复现：每个房间第一次运行时，用房间的随机种子（测试的 seed）重置 math.random。
-- 引擎和本文件里的 table.random 等都用 math.random，不重置的话同一个种子每次打出的对局都不同。
do
  local orig_resume = Room.resume
  Room.resume = function(self, ...)
    if not self._chaos_seeded then
      self._chaos_seeded = true
      math.randomseed(tonumber(self._rand_seed) or 1)
    end
    return orig_resume(self, ...)
  end

  -- 默认 AI 出牌时用 pairs(以技能名为键的表) 收集 AI 策略，再用 fk.sorted_pairs 按优先级挑（同分取先到的），
  -- 于是同分时选哪张牌取决于字符串哈希顺序。对「AI 策略列表」先按技能名排一次，同分时就固定了。
  local orig_sorted_pairs = fk.sorted_pairs
  fk.sorted_pairs = function(t, val_func, reverse)
    if type(t) == "table" and #t > 1 and type(t[1]) == "table" and type(t[1].skill_name) == "string" then
      t = table.simpleClone(t)
      table.sort(t, function(a, b) return tostring(a.skill_name) < tostring(b.skill_name) end)
    end
    return orig_sorted_pairs(t, val_func, reverse)
  end

  -- 引擎的 Room:makeGeneralPile 用 pairs(Fk.generals) 建武将牌堆；字符串键的遍历顺序每次运行都不同
  -- （Lua 的字符串哈希种子随进程变），所以同种子下备选武将、同名武将留哪张都会变。这里按名字排序后
  -- 再用房间随机数洗牌，逻辑和原函数一致。
  Room.makeGeneralPile = function(self)
    local trueNames = {}
    local ret = {}
    local enableSameName = self:getSettings("disableSameConvert")
    if self.game_started and not enableSameName then
      for _, player in ipairs(self.players) do
        trueNames[Fk.generals[player.general].trueName] = true
      end
    end
    local names = {}
    for name in pairs(Fk.generals) do table.insert(names, name) end
    table.sort(names)
    for _, name in ipairs(names) do
      local general = Fk.generals[name]
      if Fk:canUseGeneral(name) and (enableSameName or not trueNames[general.trueName]) then
        table.insert(ret, name)
        trueNames[general.trueName] = true
      end
    end
    self:shuffleTable(ret)
    self.general_pile = ret
    return true
  end
end

-- 面板上的可选项列表按固定顺序排（pairs 遍历的顺序每次运行可能不同，会破坏可复现）
local function sorted(list)
  local ret = table.simpleClone(list)
  table.sort(ret, function(a, b)
    if type(a) == type(b) and (type(a) == "number" or type(a) == "string") then return a < b end
    if type(a) == "table" and type(b) == "table" and a.id and b.id then return a.id < b.id end
    return tostring(a) < tostring(b)
  end)
  return ret
end

--- 这个询问是不是图鉴技能发起的：返回技能名
---@param ai SmartAI
---@param name string? 询问自带的技能名
local function tjOwner(ai, name)
  if isTj(name) then return name end
  if name == "trigger" then return nil end -- 「选择先发动哪个技能」不是某个技能的询问
  if name == nil or name == "" or Fk.skills[name] == nil then
    local cur = ai:currentSkill()
    if cur and isTj(cur.name) then return cur.name end
  end
end

--- 普通 interaction（下拉框 / 牌名框 / 数字框 / 多选框）：随机挑一个值
local function randomInteractionValue(spec)
  if type(spec) ~= "table" then return nil end
  if spec.type == "spin" and spec.from and spec.to then
    return math.random(spec.from, math.max(spec.from, spec.to))
  end
  local list = spec.choices or spec.options
  if type(list) ~= "table" or #list == 0 then return nil end
  if spec.type == "checkbox" then
    local min = math.max(spec.min_num or 1, 0)
    local max = math.min(spec.max_num or #list, #list)
    if min > max then return nil end
    return table.random(list, math.random(min, max))
  end
  return table.random(list)
end

--- 选牌名的技能（interaction_helper 泛转化技 / 引擎的 virtual_viewas 视为使用框）的可选牌名
---@param ai SmartAI
---@param skill ButtonSkill
local function nameChoices(ai, skill)
  if skill.interaction_helper then
    local ok, helper = pcall(function()
      return skill:interaction_helper(ai.player, table.simpleClone(ai.handler.pendings or {}),
        table.map(ai.handler.selected_targets or {}, Util.Id2PlayerMapper))
    end)
    if ok and type(helper) == "table" then
      return helper.choices or helper.options or {}
    end
    return {}
  end
  if skill.name == "virtual_viewas" then
    local all = skill.all_choices
    if type(all) == "table" and (#all > 1 or skill.namebox) then
      return skill.choices or all
    end
  end
end

--- 绕过 UI 的选项框流程，直接定下泛转化技的牌名（等同于玩家在牌名框里点了这个名字）
local function setCardName(ai, skill, name)
  skill.interaction.data = name
  local spec = skill.interaction.spec
  if type(spec) == "table" then
    spec.result = { name = name, option = name, cards = table.simpleClone(ai.handler.pendings or {}) }
    spec.UIrequest = nil
  end
  ai.handler:initiateTargets()
end

--- 选牌范围：泛转化技从 filterPattern / card_filter 取，取不到就按至少 0 张、至多 1 张
local function cardRange(ai, skill)
  if skill.name == "virtual_viewas" then
    local cf = skill.card_filter
    if type(cf) == "table" and type(cf.n) == "table" and #(skill.subcards or {}) == 0 then
      return cf.n[1] or 0, cf.n[2] or 0
    end
    return 0, 0
  end
  local ok, vp = pcall(function() return skill:filterPattern(ai.player, nil, ai.handler.pendings or {}) end)
  if ok and type(vp) == "table" then
    if vp.subcards then return 0, 0 end
    return vp.min_num or 0, vp.max_num or 0
  end
  local ok2, lo = pcall(function() return skill:getMinCardNum(ai.player) end)
  local ok3, hi = pcall(function() return skill:getMaxCardNum(ai.player) end)
  return ok2 and lo or 0, ok3 and hi or 1
end

--- 拼出当前面板的回复（服务器端按 OK 不返回回复，和官方 AI 策略一样直接拼）
local function buildReply(ai)
  if not ai:okButtonEnabled() then return nil end
  local targets = table.map(ai:getSelectedTargets(), Util.IdMapper)
  local cur = ai:getSelectedSkill()
  if cur then
    local sk = Fk.skills[cur]
    return {
      card = { skill = cur, subcards = ai:getSelectedCards() },
      targets = targets,
      interaction_data = sk and sk.interaction and sk.interaction.data,
    }
  end
  local c = ai.handler.selected_card
  if c then
    return { card = c:getEffectiveId() or c.id, targets = targets }
  end
end

--- 随机点角色（和牌），能确定就有一定概率停下
local function clickAround(ai, cards_too)
  for _ = 1, 12 do
    if ai:okButtonEnabled() and math.random() < 0.4 then break end
    local cards = cards_too and sorted(ai:getEnabledCards()) or {}
    local targets = sorted(ai:getEnabledTargets())
    if #cards == 0 and #targets == 0 then break end
    if #targets == 0 or (#cards > 0 and math.random() < 0.5) then
      ai:selectCard(table.random(cards), true)
    else
      ai:selectTarget(table.random(targets), true)
    end
  end
end

--- 在当前面板上随机点选牌和角色，能确定就确定。返回回复（失败返回 nil）
---@param ai SmartAI
local function randomFill(ai)
  local handler = ai.handler
  local sname = handler and handler.skill_name
  local skill = sname and Fk.skills[sname]
  local names = skill and skill.interaction and nameChoices(ai, skill)
  if names then
    -- 泛转化技：先选牌（牌名可能取决于选的牌），再定牌名，最后选目标
    local lo, hi = cardRange(ai, skill)
    for _ = 1, math.max(hi, 0) do
      local n = #ai:getSelectedCards()
      if n >= hi or (n >= lo and math.random() < 0.4) then break end
      local cards = sorted(ai:getEnabledCards())
      if #cards == 0 then break end
      ai:selectCard(table.random(cards), true)
    end
    names = nameChoices(ai, skill) or {}
    local pool = table.simpleClone(names)
    for _ = 1, 3 do
      if #pool == 0 then break end
      local name = table.random(pool)
      table.removeOne(pool, name)
      setCardName(ai, skill, name)
      clickAround(ai, false)
      local r = buildReply(ai)
      if r then return r end
      ai:unSelectAllTargets()
    end
    CH.fail = (CH.fail or 0) + 1
    return nil
  end
  -- 有弹窗选项（interaction）的技能：随机挑一个选项
  if skill and skill.interaction then
    local spec = skill.interaction.spec
    if type(spec) ~= "table" then
      local ok, s = pcall(function() return skill:interaction(ai.player) end)
      spec = ok and s or nil
    end
    local v = randomInteractionValue(spec)
    if v ~= nil then
      pcall(function() handler:update("Interaction", "1", "update", v) end)
    end
  end
  clickAround(ai, true)
  local r = buildReply(ai)
  if r then return r end
  CH.fail = (CH.fail or 0) + 1
end

-- 测试环境里有一个假客户端（ClientInstance），但电脑的面板不是它的 current_request_handler；
-- 引擎的 Player:canUseOrResponseInCurrent 等见到 ClientInstance 就去取这个 handler，取到 nil 就报错
-- （真服务器上没有 ClientInstance，真客户端上 handler 就是当前面板，都不会这样）。乱打电脑自己点面板时
-- 临时把当前面板挂上去，模拟真客户端，免得测试环境自己的假错误盖住技能的真错误。
-- 只包乱打自己的那部分；交回默认 AI 时不挂，默认 AI 的行为保持原样。
local function asClient(ai, fn)
  local ci = ClientInstance
  if not ci or not ai.handler then return fn() end
  local old = ci.current_request_handler
  ci.current_request_handler = ai.handler
  local r = table.pack(xpcall(fn, function(e) return debug.traceback(tostring(e), 2) end))
  ci.current_request_handler = old
  if not r[1] then error(r[2], 0) end
  return table.unpack(r, 2, r.n)
end

--- 试着按一个可用的图鉴技能按钮并随机填完。成功返回回复
---@param ai SmartAI
local function tryTjButton(ai)
  local options = {}
  for _, s in ipairs(sorted(ai:getEnabledSkills())) do
    if isTj(s) then table.insert(options, s) end
  end
  if #options == 0 then return nil end
  local s = table.random(options)
  count(s)
  ai:selectSkill(s, true)
  local ret = randomFill(ai)
  if ret then
    markUsed(s)
    return ret
  end
  ai:unSelectAll()
end

-- 出牌阶段：一半概率先试一个可用的图鉴技能或图鉴自制牌；每名角色每个出牌阶段最多试 6 次
local orig_play = SmartAI.handlePlayCard
function SmartAI:handlePlayCard()
  local room = self.room
  -- 用事件 id 而不是 tostring(事件)：地址会被新对象复用，次数会串到别的阶段，破坏可复现
  local ev = room.logic:getCurrentEvent()
  local key = tostring(ev and ev.id) .. "|" .. self.player.id
  self._chaos_key = self._chaos_key or {}
  self._chaos_key[key] = (self._chaos_key[key] or 0) + 1
  if self._chaos_key[key] <= 6 and math.random() < 0.7 then
    local ret = asClient(self, function()
      local options = {}
      for _, s in ipairs(sorted(self:getEnabledSkills())) do
        if isTj(s) then table.insert(options, { skill = s }) end
      end
      for _, id in ipairs(sorted(self:getEnabledCards())) do
        if isTj(Fk:getCardById(id).name) then table.insert(options, { card = id }) end
      end
      if #options > 0 then
        local o = table.random(options)
        local name = o.skill or Fk:getCardById(o.card).name
        count(name)
        if o.skill then self:selectSkill(o.skill, true) else self:selectCard(o.card, true) end
        local ret = randomFill(self)
        if ret then
          markUsed(name)
          return ret
        end
        self:unSelectAll()
      end
    end)
    if ret then return ret end
  end
  return orig_play(self)
end

-- 引擎替技能弹出的选人 / 选牌 / 弃牌 / 选牌和人 / 视为使用面板（room:askToChoosePlayers 等）。
-- 分配牌等复杂面板（distribution_select_skill 等）交给引擎默认处理。
local ENGINE_PANELS = {
  choose_players_skill = true, choose_cards_skill = true, discard_skill = true,
  ex__choose_skill = true, virtual_viewas = true,
}

-- 被询问使用技能（技能自己发起的选牌 / 选人等）：没有 AI 策略的图鉴技能，随机选
local orig_active = SmartAI.handleAskForUseActiveSkill
function SmartAI:handleAskForUseActiveSkill()
  local ret, val = orig_active(self)
  local hname = self.handler.skill_name
  local ex = self.data and self.data[4]
  local owner
  if isTj(hname) then
    owner = hname
  elseif hname and ENGINE_PANELS[hname] then
    -- 面板替谁弹出：请求里带的技能名（on_cost 里询问时引擎的「当前技能」可能取不到）
    owner = tjOwner(self, type(ex) == "table" and ex.skillName or nil)
  end
  if not owner then return ret, val end

  local cancelable = self.data[3]
  -- 默认 AI 可能已经点了东西或回了个空选择（空选择也算「确定」），一律丢掉重来
  self:unSelectAll()
  local tag = owner .. "?"
  if not cancelable or math.random() < 0.85 then
    count(tag)
    local r = asClient(self, function() return randomFill(self) end)
    if r then
      markUsed(tag)
      return r
    end
    self:unSelectAll()
  else
    count(tag)
  end
  if cancelable then return "" end
  return ret, val
end

-- 是否发动：图鉴技能 85% 发动
local orig_invoke = SmartAI.handleAskForSkillInvoke
function SmartAI:handleAskForSkillInvoke(data)
  if isTj(data[1]) then
    return math.random() < 0.85 and "1" or ""
  end
  return orig_invoke(self, data)
end

-- 选项（room:askToChoice 走 askToChoices）：没有策略时默认 AI 回 nil，可取消的询问就总是选「取消」。
-- 图鉴技能的选项随机选：多数时候选一个非「取消」项；多选按 min/max 随机选几个。
local orig_choices = SmartAI.handleAskForChoices
function SmartAI:handleAskForChoices(data)
  local choices, minN, maxN, cancelable, sname, single = data[1], data[3][1], data[3][2], data[4], data[5], data[8]
  local owner = tjOwner(self, sname)
  if not owner or type(choices) ~= "table" then return orig_choices(self, data) end
  local tag = owner .. "?"
  local opts = table.filter(choices, function(c) return c ~= "Cancel" end)
  local has_cancel = #opts < #choices
  if #opts == 0 then count(tag) return orig_choices(self, data) end
  if (has_cancel or (cancelable and minN == 0 and not single)) and math.random() < 0.15 then
    count(tag)
    return has_cancel and { "Cancel" } or {}
  end
  count(tag, true)
  if single or maxN <= 1 then return { table.random(opts) } end
  local hi = math.min(maxN, #opts)
  local lo = math.min(math.max(minN, 1), hi)
  return table.random(opts, math.random(lo, hi))
end

local orig_choice = SmartAI.handleAskForChoice
function SmartAI:handleAskForChoice(data)
  local choices, sname = data[1], data[3]
  local owner = tjOwner(self, sname)
  if not owner or type(choices) ~= "table" then return orig_choice(self, data) end
  local opts = table.filter(choices, function(c) return c ~= "Cancel" end)
  if #opts == 0 then return orig_choice(self, data) end
  if #opts < #choices and math.random() < 0.15 then
    count(owner .. "?")
    return "Cancel"
  end
  count(owner .. "?", true)
  return table.random(opts)
end

-- 被要求用牌 / 打出牌：图鉴技能发起的询问（askToUseCard 等）多数时候随机用一张；
-- 任何用牌 / 打出询问里，若有能用的图鉴转化技按钮（如镇胆当闪），有时也按一下。
local function chaosUseOrResponse0(ai, data)
  local sname = data[1]
  local owner = tjOwner(ai, sname)
  if math.random() < 0.3 then
    local r = tryTjButton(ai)
    if r then return r end
  end
  if owner then
    local tag = owner .. "?"
    count(tag)
    if math.random() < 0.8 then
      local cards = sorted(ai:getEnabledCards())
      if #cards > 0 then
        ai:selectCard(table.random(cards), true)
        local r = randomFill(ai)
        if r then
          markUsed(tag)
          return r
        end
        ai:unSelectAll()
      end
    end
  end
end

local function chaosUseOrResponse(ai, data, orig_fn)
  local r = asClient(ai, function() return chaosUseOrResponse0(ai, data) end)
  if r then return r end
  return orig_fn(ai, data)
end

local orig_use = SmartAI.handleAskForUseCard
function SmartAI:handleAskForUseCard(data)
  return chaosUseOrResponse(self, data, orig_use)
end

local orig_resp = SmartAI.handleAskForResponseCard
if orig_resp then
  function SmartAI:handleAskForResponseCard(data)
    return chaosUseOrResponse(self, data, orig_resp)
  end
end

return CH
