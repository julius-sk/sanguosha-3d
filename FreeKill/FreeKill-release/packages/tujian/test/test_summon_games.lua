-- 让电脑用召唤技武将打完整的 4v4 对局，检查不报错、对局能结束。
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_summon_games.lua [局数] [起始种子]
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local S = require "packages.tujian.pkg.summon_util"
local N = tonumber(__args[1]) or 6
local SEED0 = tonumber(__args[2]) or 1

local GENERALS = { "tj044__juncaochun", "tj123__junwangping", "tj159__junchendao", "tj217__junhandang",
  "tj292__junlijueguosi", "tj295__jungongsunzan", "tj298__jungaoshun", "tj309__junzhangbao",
  "tj310__junwutugu", "tj314__junquyi" }

-- 发技能之前，把八名玩家的武将换成召唤技武将
local orig_attach = GameLogic.attachSkillToPlayers
local offset = 0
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
  return orig_attach(self)
end

local total_units, max_seats = 0, 0
for g = 1, N do
  offset = g - 1
  local room = H.newRoom{ ai = true, seed = SEED0 + g - 1, before_start = function(room)
    for i = 1, 4 do table.insert(room.unused_bots, FkTest.createFakePlayer(-200 - i)) end
  end }
  local crit0 = #HostLog.criticals
  H.runToEnd(room, 200000)
  local units = #table.filter(room.players, function(p) return p.tj_is_unit end)
  total_units = total_units + units
  max_seats = math.max(max_seats, #room.players)
  check(room.game_finished, "game %d finished", g)
  check(units > 0, "game %d: units were summoned (%d)", g, units)
  check(#HostLog.criticals == crit0, "game %d: no errors (%d new)", g, #HostLog.criticals - crit0)
  for i = crit0 + 1, math.min(#HostLog.criticals, crit0 + 3) do
    printf("  ERROR: %s", tostring(HostLog.criticals[i]):sub(1, 900))
  end
  printf("game %d: seats %d, unit seats %d", g, #room.players, units)
  H.close(room)
end
printf("summon games: %d games, %d unit seats in total, at most %d seats", N, total_units, max_seats)
H.finish("tujian summon games")
