-- 让电脑只用某一批武将打完整的 4v4 对局：检查不报错、对局能结束，并统计每个技能实际发动的次数。
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part_games.lua <批次> [局数] [起始种子] [chaos|plain]
-- 默认用「乱打」电脑（test/chaos_ai.lua）：主动随机尝试图鉴技能，否则电脑几乎不发动图鉴技能。
-- 批次的武将名单在 test/part_generals.lua（由 tools/gen_part_list.py 生成）。该批次必须已在 init.lua 里启用。
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local CHAOS = (__args[4] or "chaos") ~= "plain"
local CH = CHAOS and dofile "packages/tujian/test/chaos_ai.lua" or { tried = {}, done = {} }
local PART = __args[1] or "part01"
local N = tonumber(__args[2]) or 4
local SEED0 = tonumber(__args[3]) or 1

local GENERALS = table.filter(LISTS[PART] or {}, function(n) return Fk.generals[n] ~= nil end)
check(#GENERALS > 0, "%s: %d generals loaded (of %d listed)", PART, #GENERALS, #(LISTS[PART] or {}))

-- 发技能之前，把八名玩家的武将换成本批武将（每局轮换，保证每个武将都上场）
local orig_attach = GameLogic.attachSkillToPlayers
local offset = tonumber(__args[5]) or 0  -- 第五个参数：从第几个武将开始轮换
GameLogic.attachSkillToPlayers = function(self)
  local room = self.room
  for i, p in ipairs(room.players) do
    local name = GENERALS[(i + offset - 1) % #GENERALS + 1]
    local g = Fk.generals[name]
    room:setPlayerGeneral(p, name, true, true)
    room:setPlayerProperty(p, "kingdom", g.kingdom)
    room:setPlayerProperty(p, "maxHp", g.maxHp)
    room:setPlayerProperty(p, "hp", g.hp)
  end
  -- 备选武将是在强制换将之前抽的，可能和场上某人（包括自己）现在的武将重复 → 换一个不重复的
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

-- 统计技能发动：每次记一笔技能使用记录（整局，含之后被换下的武将）
local used = {}
local orig_add = ServerPlayer.addSkillUseHistory
ServerPlayer.addSkillUseHistory = function(self, name, num, ...)
  if (num or 1) > 0 then
    local base = name:gsub("^#+", ""):gsub("_main_skill$", ""):gsub("_%d+_%a+$", "")
    used[base] = (used[base] or 0) + 1
  end
  return orig_add(self, name, num, ...)
end
local function collect() end

for g = 1, N do
  offset = (tonumber(__args[5]) or 0) + (g - 1) * 8
  local room = H.newRoom{ ai = true, seed = SEED0 + g - 1, before_start = function(room)
    for i = 1, 4 do table.insert(room.unused_bots, FkTest.createFakePlayer(-300 - i)) end
  end }
  local crit0 = #HostLog.criticals
  H.runToEnd(room, 200000)
  check(room.game_finished, "game %d finished", g)
  local n = #HostLog.criticals - crit0
  check(n == 0, "game %d: no errors (%d new)", g, n)
  for i = crit0 + 1, math.min(#HostLog.criticals, crit0 + 3) do
    printf("  ERROR: %s", tostring(HostLog.criticals[i]):sub(1, 1200))
  end
  H.close(room)
end

-- 覆盖情况：本批每个武将的技能各发动了几次
local never = {}
for _, name in ipairs(GENERALS) do
  for _, s in ipairs(Fk.generals[name]:getSkillNameList(true)) do
    if not used[s] then table.insert(never, s) end
  end
end
local tried = {}
for k, v in pairs(CH.tried) do table.insert(tried, k .. "=" .. v .. "/" .. (CH.done[k] or 0)) end
table.sort(tried)
printf("chaos tries (tried/used): %s", table.concat(tried, " "))
printf("%s: skills never invoked in %d games (%d): %s", PART, N, #never, table.concat(never, " "))
H.finish("tujian " .. PART .. " games")
