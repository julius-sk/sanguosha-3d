-- 用真正的电脑（SmartAI，不是 chaos 乱打）打完整 4v4 对局，统计每个图鉴技能被电脑「问到 / 同意 / 实际发动」的次数。
-- 用来验证给图鉴技能写的 AI（skel:addAI）有没有生效。写 AI 的方法见 docs/ai-guide.md。
--
--   SGS4V4_TEST_EXTRA=tujian timeout 290 python -u packages/sgs4v4/test/luarun.py packages/tujian/test/test_ai_games.lua <武将> [局数] [起始种子] [轮换起点] [额外AI文件]
--
--   <武将>      批次名（part00，名单在 test/part_generals.lua），或逗号分隔的武将内部名（tj166__guanning,tj172__xizheng）
--   局数        默认 3；超过时间预算（环境变量 TJ_AI_BUDGET 秒，默认 240）就不再开新局
--   起始种子    默认 1
--   轮换起点    默认 0：第 g 局八个座位依次用名单的第 offset+(g-1)*8+1.. 个武将（不够就循环）
--   额外AI文件  可选，游戏目录内的 lua 文件路径（可多个，逗号分隔；也可用环境变量 TJ_AI_EXTRA）。
--               在开局前 dofile，用来试写 AI 而不改技能文件：文件里 Fk.skills["技能名"]:getSkeleton():addAI(...)
--
-- 输出：只列出实际上场的武将的技能，每个技能一行：
--   AI     Y = 技能骨架上挂了 AI 策略（skel.ai_strategies 非空）；- = 没有
--   invoke 「是否发动」(askToSkillInvoke)：电脑答「是」的次数/被问次数。没有 InvokeStrategy 时永远答否
--   panel  技能自己的选牌/选人/弃牌面板 (askToChoosePlayers/askToCards/askToDiscard/askToUseActiveSkill...)：
--          给出了答复的次数/被问次数。注意不可取消的面板引擎会替没写 AI 的技能随便选，所以「答复」不代表有 AI
--   choice 选项询问 (askToChoice/askToChoices，都走 AskForChoices) 的次数。没有 ChoicesStrategy 时：
--          有 "Cancel" 选项就选 Cancel，否则选第一项
--   play   出牌阶段及被要求使用/打出牌时：电脑点了这个技能按钮的次数/按钮可按的次数
--   used   技能实际发动次数（按骨架名记的 addSkillUseHistory），锁定技也算在内
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local getenv = (fk.os or __os or os).getenv

local WHO = __args[1] or "part00"
local N = tonumber(__args[2]) or 3
local SEED0 = tonumber(__args[3]) or 1
local OFFSET0 = tonumber(__args[4]) or 0
local BUDGET = tonumber(getenv("TJ_AI_BUDGET") or "") or 240

local listed = LISTS[WHO]
if not listed then listed = WHO:split(",") end
local GENERALS = table.filter(listed, function(n) return Fk.generals[n] ~= nil end)
check(#GENERALS > 0, "%s: %d generals loaded (of %d listed)", WHO, #GENERALS, #listed)
for _, n in ipairs(listed) do
  if not Fk.generals[n] then printf("  not loaded: %s", n) end
end

-- 额外 AI 文件（试写 AI 用）
local extra = __args[5] or getenv("TJ_AI_EXTRA")
if extra and extra ~= "" then
  for _, path in ipairs(extra:split(",")) do
    local ok, err = pcall(dofile, path)
    check(ok, "load extra AI %s: %s", path, tostring(err))
    if ok then printf("loaded extra AI: %s", path) end
  end
end

local function isTj(name) return type(name) == "string" and name:find("^#?tj") ~= nil end
local function base(name)
  return (name:gsub("^#+", ""):gsub("_main_skill$", ""):gsub("_%d+_%a+$", ""))
end

-- 技能骨架上有没有 AI 策略
local function hasAI(sname)
  local sk = Fk.skills[sname]
  local skel = sk and sk:getSkeleton()
  return skel ~= nil and next(skel.ai_strategies) ~= nil
end

local S = {} -- [技能名] = 计数
local function newStat() return { inv = 0, inv_y = 0, pan = 0, pan_y = 0, ch = 0, offer = 0, pick = 0, used = 0 } end
local function st(name)
  name = base(name)
  S[name] = S[name] or newStat()
  return S[name]
end
-- 是否真的选了东西：面板答复里有牌、目标或弹窗值；选项答复非空
local function answered(ret)
  if ret == nil or ret == "" or ret == "__cancel" then return false end
  if type(ret) ~= "table" then return true end
  if ret.card == nil then return #ret > 0 end
  local subs = type(ret.card) == "table" and ret.card.subcards or {}
  return #(ret.targets or {}) > 0 or #subs > 0 or ret.interaction_data ~= nil
end

-- 1. 实际发动
local orig_add = ServerPlayer.addSkillUseHistory
ServerPlayer.addSkillUseHistory = function(self, name, num, ...)
  -- 引擎每次发动记两笔（效果名 + 骨架名，或 骨架名 + "#名_main_skill"），只数骨架名那一笔
  if (num or 1) > 0 and isTj(name) and Fk.skill_skels[name] then st(name).used = st(name).used + 1 end
  return orig_add(self, name, num, ...)
end

-- 2. 询问类：是否发动 / 选项 / 多选 / 技能自己的选牌选人面板
local function wrapAsk(method, key, nameOf)
  local orig = SmartAI[method]
  SmartAI[method] = function(self, data)
    local name = nameOf(self, data)
    local ret, val = orig(self, data)
    if isTj(name) then
      local s = st(name)
      s[key] = s[key] + 1
      if answered(ret) and s[key .. "_y"] then s[key .. "_y"] = s[key .. "_y"] + 1 end
    end
    return ret, val
  end
end
wrapAsk("handleAskForSkillInvoke", "inv", function(_, d) return d[1] end)
wrapAsk("handleAskForChoice", "ch", function(_, d) return d[3] end)
wrapAsk("handleAskForChoices", "ch", function(_, d) return d[5] end)
wrapAsk("handleAskForUseActiveSkill", "pan", function(self, d)
  local ex = d[4]
  return type(ex) == "table" and ex.skillName or d[1]
end)

-- 3. 出牌阶段 / 被要求使用牌时：技能按钮可按几次、电脑选了几次
local function wrapPanel(method)
  local orig = SmartAI[method]
  SmartAI[method] = function(self, data)
    local offered = table.filter(self:getEnabledSkills(), isTj)
    for _, s in ipairs(offered) do st(s).offer = st(s).offer + 1 end
    local ret, val = orig(self, data)
    if type(ret) == "table" and type(ret.card) == "table" and isTj(ret.card.skill) then
      st(ret.card.skill).pick = st(ret.card.skill).pick + 1
    end
    return ret, val
  end
end
wrapPanel("handlePlayCard")
wrapPanel("handleAskForUseCard")
wrapPanel("handleAskForResponseCard")

-- 4. 无头环境修正：测试进程里有一个假客户端 ClientInstance，真服务器上没有。它在时
--    ai:doOKButton() 把答复发给假客户端界面而不是返回（电脑出闪、桃、无懈全部变成取消），
--    getViewAsCardNames 等也会因为没有 current_request_handler 报错。电脑思考期间把它藏起来，和真服务器一致。
--    设 TJ_AI_KEEP_CLIENT=1 可以关掉这个修正（对比用）。
local ok_nil, ok_total = 0, 0
if getenv("TJ_AI_KEEP_CLIENT") ~= "1" then
  local orig_reply = SmartAI.makeReply
  SmartAI.makeReply = function(self, ...)
    local ci = ClientInstance
    ClientInstance = nil
    local ok, ret
    if getenv("TJ_AI_TRACE") == "1" then ok, ret = xpcall(orig_reply, debug.traceback, self, ...)  -- 调试：带完整调用栈
    else ok, ret = pcall(orig_reply, self, ...) end
    ClientInstance = ci
    if not ok then error(ret, 0) end
    return ret
  end
end
do
  local orig_ok = AI.doOKButton
  AI.doOKButton = function(self, ...)
    local ret = orig_ok(self, ...)
    if self:okButtonEnabled() then
      ok_total = ok_total + 1
      if ret == nil then ok_nil = ok_nil + 1 end
    end
    return ret
  end
end

-- 换武将：发技能前把八个座位换成名单里的武将
local offset = OFFSET0
local orig_attach = GameLogic.attachSkillToPlayers
GameLogic.attachSkillToPlayers = function(self)
  for i, p in ipairs(self.room.players) do
    local name = GENERALS[(i + offset - 1) % #GENERALS + 1]
    local g = Fk.generals[name]
    self.room:setPlayerGeneral(p, name, true, true)
    self.room:setPlayerProperty(p, "kingdom", g.kingdom)
    self.room:setPlayerProperty(p, "maxHp", g.maxHp)
    self.room:setPlayerProperty(p, "hp", g.hp)
  end
  -- 备选武将是在强制换将之前抽的，可能和场上某人现在的武将重复 → 换一个不重复的（同 test_part_games.lua）
  local room = self.room
  local st = H.C.getState(room)
  local taken = {}
  for _, p in ipairs(room.players) do taken[Fk.generals[p.general].trueName] = true end
  for _, p in ipairs(room.players) do
    local b = st.backup[p.id]
    if b and Fk.generals[b] then
      if taken[Fk.generals[b].trueName] then
        local fresh = room:findGenerals(function(n)
          return Fk.generals[n] and not taken[Fk.generals[n].trueName]
        end, 1)[1]
        st.backup[p.id] = fresh
        H.C.notifyBackup(room, p)
        b = fresh
      end
      if b then taken[Fk.generals[b].trueName] = true end
    end
  end
  return orig_attach(self)
end

local t0 = os.clock()
local played, crit_all, on_table = 0, {}, {}
for g = 1, N do
  if g > 1 and os.clock() - t0 > BUDGET then
    printf("time budget %ds used up after %d games", BUDGET, played)
    break
  end
  offset = OFFSET0 + (g - 1) * 8
  local seats = {}
  for i = 1, 8 do
    seats[i] = GENERALS[(i + offset - 1) % #GENERALS + 1]
    on_table[seats[i]] = true
  end
  local tg = os.clock()
  local used0 = {}
  for name, st in pairs(S) do used0[name] = st.used end
  local crit0 = #HostLog.criticals -- 先记：newRoom 的第一次 resume 可能就把整局打完
  local room, rec = H.newRoom{ ai = true, seed = SEED0 + g - 1 }
  H.runToEnd(room, 200000)
  played = played + 1
  check(room.game_finished, "game %d finished", g)
  local n = #HostLog.criticals - crit0
  printf("game %d seed %d: %s rounds=%s winner=%s criticals=%d %.0fs", g, SEED0 + g - 1, table.concat(seats, " "),
    tostring(room:getBanner("RoundCount")), tostring(rec.winners), n, os.clock() - tg)
  -- 长局诊断（轮数 > TJ_AI_LONG，默认 25）：伤害/回复/死亡/用牌次数和本局用得最多的图鉴技能
  local rounds = tonumber(room:getBanner("RoundCount")) or 0
  if rounds > (tonumber(getenv("TJ_AI_LONG") or "") or 25) then
    local rcd = room.logic.event_recorder
    local function cnt(et) return #(rcd[et] or {}) end
    local dmg = 0
    for _, e in ipairs(rcd[GameEvent.Damage] or {}) do dmg = dmg + ((e.data and e.data.damage) or 0) end
    local slash = #table.filter(rcd[GameEvent.UseCard] or {}, function(e)
      return e.data and e.data.card and e.data.card.trueName == "slash" end)
    local top = {}
    for name, st in pairs(S) do
      local d = st.used - (used0[name] or 0)
      if d > 0 then table.insert(top, { name, d }) end
    end
    table.sort(top, function(a, b) return a[2] > b[2] end)
    local tops = {}
    for i = 1, math.min(10, #top) do tops[i] = top[i][1] .. "=" .. top[i][2] end
    printf("  LONG GAME: damage events=%d (pts %d) recover=%d hpLost=%d deaths=%d useCard=%d slash=%d; top tj: %s",
      cnt(GameEvent.Damage), dmg, cnt(GameEvent.Recover), cnt(GameEvent.LoseHp), cnt(GameEvent.Death),
      cnt(GameEvent.UseCard), slash, table.concat(tops, " "))
    local alive = {}
    for _, p in ipairs(room.players) do
      table.insert(alive, string.format("%s%s(%d/%d,%s)", p.dead and "x" or "", p.general, p.hp, p.maxHp, p.role))
    end
    printf("  final: %s", table.concat(alive, " "))
  end
  for i = crit0 + 1, #HostLog.criticals do
    local msg = tostring(HostLog.criticals[i])
    if not msg:find("^stack traceback") then
      local first = msg:match("^[^\n]*")
      crit_all[first] = (crit_all[first] or 0) + 1
      if crit_all[first] == 1 then printf("  CRITICAL: %s", msg:sub(1, 1500)) end
    end
  end
  H.close(room)
end

-- 报告：名单武将的技能逐个列出
printf("\n%-24s %-2s %9s %9s %6s %9s %5s", "skill", "AI", "invoke", "panel", "choice", "play", "used")
local seen, with_ai, used_ai, never, offstage = {}, 0, 0, {}, {}
for _, gname in ipairs(GENERALS) do
  if not on_table[gname] then table.insert(offstage, gname) end
  for _, sname in ipairs(on_table[gname] and Fk.generals[gname]:getSkillNameList(true) or {}) do
    if not seen[sname] then
      seen[sname] = true
      local s = S[sname] or newStat()
      local ai = hasAI(sname)
      if ai then with_ai = with_ai + 1 end
      if ai and s.used > 0 then used_ai = used_ai + 1 end
      if s.used == 0 then table.insert(never, sname) end
      printf("%-24s %-2s %4d/%-4d %4d/%-4d %6d %4d/%-4d %5d  %s", sname, ai and "Y" or "-", s.inv_y, s.inv,
        s.pan_y, s.pan, s.ch, s.pick, s.offer, s.used, Fk:translate(sname))
    end
  end
end
local other = {}
for name, s in pairs(S) do
  if not seen[name] and s.used > 0 then table.insert(other, name .. "=" .. s.used) end
end
table.sort(other)
local nskills = 0
for _ in pairs(seen) do nskills = nskills + 1 end
printf("\n%s: %d games, %d skills, %d with AI (%d of them seen used), %d never used", WHO, played,
  nskills, with_ai, used_ai, #never)
printf("never used: %s", table.concat(never, " "))
if #offstage > 0 then printf("generals not on the table this run (%d): %s", #offstage, table.concat(offstage, " ")) end
printf("other tj skills used (backup generals): %s", table.concat(other, " "))
printf("doOKButton with OK enabled: %d, returned nil (reply lost): %d", ok_total, ok_nil)
local tjc = 0
for first, c in pairs(crit_all) do
  if first:find("tujian", 1, true) or first:find("tj%d") then tjc = tjc + c end
end
check(tjc == 0, "%d criticals mention tujian", tjc)
H.finish("tujian AI games " .. WHO)
