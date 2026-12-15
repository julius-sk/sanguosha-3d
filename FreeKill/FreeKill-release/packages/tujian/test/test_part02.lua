-- part02 的行为测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part02.lua [序号,序号...]
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local U = dofile "packages/tujian/test/helpers.lua"

-- 登记检查：每个武将、每个技能都有名字和描述
local count_s = 0
for _, name in ipairs(LISTS.part02) do
  local g = Fk.generals[name]
  if check(g ~= nil, "general %s registered", name) then
    check(Fk:translate(name) ~= name, "general %s has a name", name)
    for _, s in ipairs(g:getSkillNameList(true)) do
      count_s = count_s + 1
      check(Fk.skills[s] ~= nil, "skill %s registered", s)
      check(Fk:translate(s) ~= s, "skill %s has a name", s)
      check(Fk:translate(":" .. s) ~= ":" .. s, "skill %s has a description", s)
    end
  end
end
printf("part02: %d generals, %d skills registered", #LISTS.part02, count_s)

local room = H.newRoom{ scripted = true, seed = 12 }
local h = U.new(room, H)
local give = h.give
local tests = {}
local function T(name, fn) table.insert(tests, { name, fn }) end
local a = room.players[1]

-- games 2026-12-13：服务器询问【无懈可击】时没有当前请求，赋绘的 enabled_at_response 曾报
-- player.lua:1240 attempt to index a nil value (local 'handler')
T("徐妏·赋绘 无懈询问时不报错", function()
  give(a, "tj087__fuhui")
  a:drawCards(2, "test")
  local sk = Fk.skills["tj087__fuhui"]
  local old_pattern = Fk.currentResponsePattern
  local old_handler = ClientInstance and ClientInstance.current_request_handler
  if ClientInstance then ClientInstance.current_request_handler = nil end
  Fk.currentResponsePattern = "nullification"
  local ok, ret = pcall(function() return sk:enabledAtResponse(a, false) end)
  Fk.currentResponsePattern = old_pattern
  if ClientInstance then ClientInstance.current_request_handler = old_handler end
  check(ok, "赋绘: enabledAtResponse without a request handler does not error (%s)", tostring(ret))
  check(ok and ret, "赋绘: can answer a nullification ask with two hand cards")
end)

-- games 2026-12-13：同上，承奉的 enabled_at_response 在无懈询问时报 handler nil
T("界荀彧·承奉 无懈询问时不报错", function()
  give(a, "tj014__chengfeng")
  local id = h.take(a, function(cd) return cd.color == Card.Black end)
  a:addToPile("tj014__kuangzuo", id, true, "test")
  room:setPlayerMark(a, "tj014__chengfeng_activated", 1)
  local sk = Fk.skills["tj014__chengfeng"]
  local old_pattern = Fk.currentResponsePattern
  local old_handler = ClientInstance and ClientInstance.current_request_handler
  if ClientInstance then ClientInstance.current_request_handler = nil end
  Fk.currentResponsePattern = "nullification"
  local ok, ret = pcall(function() return sk:enabledAtResponse(a, false) end)
  Fk.currentResponsePattern = old_pattern
  if ClientInstance then ClientInstance.current_request_handler = old_handler end
  room:setPlayerMark(a, "tj014__chengfeng_activated", 0)
  check(ok, "承奉: enabledAtResponse without a request handler does not error (%s)", tostring(ret))
  check(ok and ret, "承奉: a black 匡祚 can answer a nullification ask")
end)

-- games2 2026-12-13（part00 种子 600008 偏移 64）：无色“匡祚”可被选中，view_as 里 card 为 nil，
-- chengfeng.lua:56 attempt to index a nil value 'card'。无色牌不能当【闪】/【无懈可击】，不可选
T("界荀彧·承奉 无色匡祚不可选也不报错", function()
  give(a, "tj014__chengfeng")
  local id = h.take(a, function(cd) return cd.color == Card.Black end)
  a:addToPile("tj014__kuangzuo", id, true, "test")
  local cd = Fk:getCardById(id)
  local old_suit, old_color = cd.suit, cd.color
  cd.suit, cd.color = Card.NoSuit, Card.NoColor
  local sk = Fk.skills["tj014__chengfeng"]
  local ok, ret = pcall(function() return sk:viewAs(a, { id }) end)
  local okp, matched = pcall(function()
    local vp = sk:filterPattern(a, nil, {})
    return Exppattern:Parse(vp.pattern):match(cd)
  end)
  cd.suit, cd.color = old_suit, old_color
  check(ok, "承奉: view_as with a colourless 匡祚 does not error (%s)", tostring(ret))
  check(ok and ret == nil, "承奉: a colourless 匡祚 is not converted")
  check(okp and not matched, "承奉: a colourless 匡祚 is not selectable (%s)", tostring(matched))
  local okr, red = pcall(function()
    local vp = sk:filterPattern(a, nil, {})
    return Exppattern:Parse(vp.pattern):match(cd)
  end)
  check(okr and red, "承奉: a black 匡祚 is still selectable")
end)

H.run(room, function()
  for _, p in ipairs(room.players) do
    h.strip(p)
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  local want
  if __args[1] and __args[1] ~= "" then
    want = {}
    for n in __args[1]:gmatch("%d+") do want[tonumber(n)] = true end
  end
  for i, t in ipairs(tests) do
    if not want or want[i] then
      h.step(i .. " " .. t[1], function() h.reset() t[2]() end)
      for _, p in ipairs(room.players) do h.strip(p) end
    end
  end
end)

H.close(room)
H.finish("test_part02")
