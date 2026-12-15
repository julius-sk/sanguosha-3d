-- part00 的行为测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part00.lua [序号,序号...]
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local U = dofile "packages/tujian/test/helpers.lua"

-- 登记检查：每个武将、每个技能都有名字和描述
local count_s = 0
for _, name in ipairs(LISTS.part00) do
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
printf("part00: %d generals, %d skills registered", #LISTS.part00, count_s)

local room = H.newRoom{ scripted = true, seed = 7 }
local h = U.new(room, H)
local give, take, named, auto = h.give, h.take, h.named, h.auto
local tests = {}
local function T(name, fn) table.insert(tests, { name, fn }) end
local a, b, c = room.players[1], room.players[2], room.players[3]

local function useReal(p, name, tos, pred)
  local id = take(p, function(cd) return cd.trueName == name and (not pred or pred(cd)) end)
  assert(id, "no card " .. name)
  room:useCard{ from = p, tos = tos, card = Fk:getCardById(id) }
  return id
end

-- games 2026-12-13：铁骑 on_use 里引用了未定义的全局 tj287__tieqi，发动即报错
T("马腾·铁骑", function()
  give(a, "tj287__tieqi")
  h.inTurn(a, function()
    auto(function() useReal(a, "slash", { b }) end)
    check(b:getMark("@@tj287__tieqi-turn") > 0, "铁骑: target is marked (non-compulsory skills invalid this turn)")
  end)
end)

-- games 2026-12-13：对局里从未发动，确认连续两张同名牌能触发
T("威蔡文姬·才韵", function()
  give(a, "tj039__caiyun")
  h.inTurn(a, function()
    auto(function()
      useReal(a, "slash", { b })
      local n = #a:getCardIds("h")
      useReal(a, "slash", { b })
      check(#a:getCardIds("h") >= n + 1, "才韵: same-name -> draw 3 discard 2 (%d -> %d)", n, #a:getCardIds("h"))
    end)
  end)
  check(a:usedSkillTimes("tj039__caiyun", Player.HistoryGame) >= 1, "才韵: invoked on the 2nd slash")
end)

T("许靖·才瑕", function()
  give(a, "tj150__caixia")
  local n = #a:getCardIds("h")
  auto(function() h.dmg(b, a, 1) end)
  check(a:usedSkillTimes("tj150__caixia", Player.HistoryGame) == 1, "才瑕: invoked after taking damage")
  check(#a:getCardIds("h") > n, "才瑕: drew cards (%d -> %d)", n, #a:getCardIds("h"))
end)

T("谋大乔·流离", function()
  give(a, "tj194__liuli")
  take(a, function() return true end)
  auto(function() useReal(b, "slash", { a }) end)
  check(a:usedSkillTimes("tj194__liuli", Player.HistoryGame) == 1, "流离: invoked when targeted by a slash")
end)

T("威蔡文姬·陈情", function()
  give(a, "tj039__chenqing")
  room:setPlayerProperty(b, "hp", 1)
  auto(function() h.dmg(c, b, 1) end)
  check(a:usedSkillTimes("tj039__chenqing", Player.HistoryGame) == 1, "陈情: invoked when someone enters dying")
end)

-- games 2026-12-13：X 只数「连续」同色牌（原先把本回合所有同色牌都算上）
T("谋徐盛·勤强", function()
  give(a, "tj212__qinqiang")
  local red = function(cd) return cd.color == Card.Red end
  local black = function(cd) return cd.color == Card.Black end
  h.inTurn(a, function()
    auto(function()
      useReal(a, "slash", { b }, red)
      useReal(a, "slash", { b }, black)
      useReal(a, "slash", { b }, red)
    end)
    check(a:usedSkillTimes("tj212__qinqiang", Player.HistoryTurn) == 0, "勤强: red, black, red -> X = 0, no trigger")
    auto(function() useReal(a, "slash", { b }, red) end)
    check(a:usedSkillTimes("tj212__qinqiang", Player.HistoryTurn) == 1, "勤强: then red again -> X = 1, triggers")
  end)
end)

-- games 2026-12-13: AI response setup called enabled_at_response while no request handler existed yet
T("威曹丕·肃纲 response check without a request handler", function()
  give(a, "tj016__sugang")
  local id = take(a, function(cd) return cd.trueName == "jink" end)
  room:setCardMark(Fk:getCardById(id), "@@tj016__sugang-inhand-turn", 1)
  local sk = Fk.skills["tj016__sugang"]
  local old_pat = Fk.currentResponsePattern
  local ci = ClientInstance
  local old_h = ci and ci.current_request_handler
  Fk.currentResponsePattern = "slash"
  if ci then ci.current_request_handler = nil end
  local ok, ret = pcall(function() return sk:enabledAtResponse(a, false) end)
  Fk.currentResponsePattern = old_pat
  if ci then ci.current_request_handler = old_h end
  check(ok, "肃纲: enabled_at_response does not error without a handler (%s)", tostring(ret))
  check(ok and ret, "肃纲: still enabled for a slash use request with a marked hand card")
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
H.finish("test_part00")
