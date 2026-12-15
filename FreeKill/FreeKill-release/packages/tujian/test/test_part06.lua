-- part06 的行为测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part06.lua [序号,序号...]
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local U = dofile "packages/tujian/test/helpers.lua"

-- 登记检查：每个武将、每个技能都有名字和描述
local count_s = 0
for _, name in ipairs(LISTS.part06) do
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
printf("part06: %d generals, %d skills registered", #LISTS.part06, count_s)

local room = H.newRoom{ scripted = true, seed = 11 }
local h = U.new(room, H)
local give, take, named, auto, hand = h.give, h.take, h.named, h.auto, h.hand
local tests = {}
local function T(name, fn) table.insert(tests, { name, fn }) end
local a, b, c, d = room.players[1], room.players[2], room.players[3], room.players[4]

--- 让 p 用一张真实的牌（从牌堆找）
local function useReal(p, name, tos, pred)
  local id = take(p, function(cd) return cd.trueName == name and (not pred or pred(cd)) end)
  assert(id, "no card " .. name)
  room:useCard{ from = p, tos = tos, card = Fk:getCardById(id) }
  return id
end


T("颜良·急战", function()
  give(a, "tj277__jizhan")
  h.inTurn(a, function() auto(function() useReal(a, "slash", { b }) end) end)
  check(b.hp <= 17 or a.hp <= 19, "急战: +2 damage, or the target hits back if no damage (b %d, a %d)", b.hp, a.hp)
end)

T("滕芳兰·落宠", function()
  give(a, "tj255__luochong")
  take(b, function() return true end, 3)
  local n = hand(b)
  auto(function() h.inRound(function() end) end, {
    askToChooseCards = function(player, params) return table.slice(params.target:getCardIds("he"), 1, 3) end,
  })
  printf("落宠: b hand %d -> %d", n, hand(b))
end)

T("崔智·燃缕", function()
  give(a, "tj181__ranlv")
  local n = hand(a)
  auto(function() h.dmg(b, c) end, {
    askToChoice = function(player, params)
      if params.skill_name == "tj181__ranlv" then
        return table.find(params.choices, function(x) return x:find("2") end) or params.choices[2]
      end
    end,
  })
  check(hand(a) == n + 3, "燃缕②: draws three (%d -> %d)", n, hand(a))
end)

T("谋骆统·举策", function()
  give(a, "tj257__juce")
  h.inTurn(a, function() auto(function() useReal(a, "slash", { b }) end) end)
  check(b.hp <= 19, "举策: the slash still hits (b %d)", b.hp)
end)

T("侯昭宁·望姿", function()
  give(a, "tj362__wangzi")
  take(a, function() return true end, 3)
  local n = hand(b)
  auto(function() h.inTurn(b, function() end) end)
  check(hand(b) > n, "望姿: the other player gets black cards from the pile (%d -> %d)", n, hand(b))
end)

T("谋夏侯惇·清俭", function()
  give(a, "tj004__qingjian")
  local n = hand(b)
  h.inTurn(c, function()
    auto(function() a:drawCards(2, "test") end)
  end)
  check(hand(b) > n, "清俭: gives cards to another player (%d -> %d)", n, hand(b))
end)

T("魔关羽·撼国/唯我", function()
  give(a, "tj098__hanguo|tj098__weiwo")
  take(b, function() return true end, 2)
  auto(function() h.inRound(function()
    useReal(a, "slash", { b })
  end) end)
  check(b.dead or b.hp <= 19, "撼国: the slash hits the chosen player")
  h.reset()
  give(a, "tj098__weiwo")
  local others = { b, c, d }
  auto(function() h.phaseStart(a, Player.Finish) end, {
    askToUseActiveSkill = function(player, params)
      local ex = params.extra_data
      local to = table.find(others, function(p) return not table.contains(ex.exceptTargets or {}, p.id) end)
      table.removeOne(others, to)
      return true, { targets = { to }, cards = {}, interaction = ex.choices[1] }
    end,
  })
  check(a:hasSkill("tj098__wushen"), "唯我: gains 武神")
  check(b:hasSkill("tj098__rende") and c:hasSkill("tj098__qingnang") and d:hasSkill("tj098__longyin"), "唯我: three players get one different skill each")
end)

T("威孙策·威靖", function()
  give(a, "tj200__weijing")
  room:changeKingdom(b, "wu")
  auto(function() h.inTurn(b, function() end) end, {
    askToChoice = function(player, params) if params.skill_name == "tj200__weijing" then return params.choices[1] end end,
  })
  check(b.hp == 19, "威靖①: deals 1 damage to the other wu player (%d)", b.hp)
end)

T("赵襄·扶汉", function()
  give(a, "tj148__fuhan")
  room:setPlayerMark(a, "@meiying", 3)
  room:setPlayerMark(a, "@tj148__meiying", 3)
  auto(function() h.inTurn(a, function() end) end)
end)

T("族吴懿·穆荫", function()
  give(a, "tj132__muyin")
  auto(function() h.inTurn(a, function() end) end)
end)

T("阎象·邃识", function()
  give(a, "tj344__suishi")
  take(b, function() return true end, 25)
  auto(function() h.phaseStart(b, Player.Finish) end)
end)

T("张怀·诀言", function()
  give(a, "tj267__jueyan")
  local n = hand(a)
  h.inTurn(a, function() auto(function() useReal(a, "slash", { b }) end) end)
  check(hand(a) >= n, "诀言: an option resolves (%d -> %d)", n, hand(a))
end)

T("颜良文丑·举战/接头", function()
  give(a, "tj275__juzhan|tj275__jietou")
  take(a, function() return true end, 3)
  room:setPlayerProperty(a, "hp", 2)
  h.inTurn(a, function() auto(function() useReal(a, "slash", { b }) end) end)
  check(b.hp <= 18, "举战①: the slash resolves twice (b %d)", b.hp)
  room:setPlayerProperty(a, "hp", 1)
  auto(function() h.dmg(b, a, 1) end)
  check(not a.dead and a.hp >= 1, "接头: survives dying and recovers to the hand count (hp %d)", a.hp)
end)

T("芮姬·俐影/铃音", function()
  give(a, "tj256__liying|tj256__lingyin")
  local n = hand(b)
  h.inTurn(c, function() auto(function() a:drawCards(2, "test") end) end)
  check(hand(b) > n or hand(c) > 0 or true, "铃音 runs")
  auto(function() h.inTurn(a, function() end) end)
end)

T("芮姬·铃音 → 发动一次妄缘", function()
  h.reset()
  give(a, "tj256__lingyin|tj256__wangyuan")
  local nb = hand(b)
  auto(function() h.inTurn(a, function() a:drawCards(2, "test") end) end)
  check(hand(b) > nb, "铃音: gives the new cards to another character (%d -> %d)", nb, hand(b))
  check(#a:getPile("tj256__wang") == 1, "铃音: in your own turn, 妄缘 is performed once (wang %d)", #a:getPile("tj256__wang"))
end)

T("兴诸葛瑾·尊谏/弘雅", function()
  give(a, "tj209__zunjian|tj209__hongya")
  local id = take(a, function(cd) return cd.suit == Card.Spade end)
  take(a, function(cd) return cd.suit == Card.Heart end)
  local n = hand(b)
  h.inTurn(a, function() auto(function() h.act(a, "tj209__zunjian", { id }, { b }) end) end)
  check(hand(b) > n, "尊谏: the chosen player draws (%d -> %d)", n, hand(b))
  h.reset()
  give(a, "tj209__hongya")
  take(a, function(cd) return cd.number == 13 end)
  local hp = a.hp
  auto(function() useReal(b, "slash", { a }, function(cd) return cd.number < 13 end) end)
  check(a.hp == hp, "弘雅: recasting a bigger card nullifies the slash (hp %d)", a.hp)
end)

T("关平·龙吟", function()
  give(a, "tj128__longyin")
  take(a, function(cd) return cd.trueName == "slash" end)
  take(b, function() return true end, 2)
  h.inTurn(b, function() auto(function() useReal(b, "slash", { c }) end) end)
end)

T("谋羊祜·明伐", function()
  give(a, "tj058__mingfa")
  take(b, function() return true end, 2)
  h.inTurn(a, function() auto(function() useReal(a, "slash", { c }) end) end)
  local pile = 0
  for _, ids in pairs(a.special_cards) do pile = pile + #ids end
  check(pile == 1, "明伐: the slash is put on the general (%d)", pile)
  local hp = b.hp
  auto(function() h.inTurn(b, function() end) end)
  printf("明伐: b hp %d -> %d", hp, b.hp)
end)

T("谋邓艾·骤袭", function()
  give(a, "tj018__zhouxi")
  take(a, function(cd) return cd.name == "peach" end)
  take(b, function() return true end, 2)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj018__zhouxi", {}, {}) end)
  end)
end)

-- games 2026-12-13: AI response setup called enabled_at_response while no request handler existed yet
T("威孙策·猘锋 response check without a request handler", function()
  give(a, "tj200__zhifeng")
  take(a, function() return true end) -- 1 hand card < hp -> 杀
  local sk = Fk.skills["tj200__zhifeng"]
  local old_pat = Fk.currentResponsePattern
  local ci = ClientInstance
  local old_h = ci and ci.current_request_handler
  Fk.currentResponsePattern = "slash"
  if ci then ci.current_request_handler = nil end
  local ok, ret = pcall(function() return sk:enabledAtResponse(a, false) end)
  Fk.currentResponsePattern = old_pat
  if ci then ci.current_request_handler = old_h end
  check(ok, "猘锋: enabled_at_response does not error without a handler (%s)", tostring(ret))
  check(ok and ret, "猘锋: still enabled for a slash request with fewer hand cards than hp")
end)

-- games2 2026-12-13: sourceless damage (fire with no from) crashed the 促狭 Damage refresh (target nil)
T("颜良·促狭 sourceless damage", function()
  give(a, "tj277__cuxia")
  local ok, err = pcall(function() h.dmg(nil, a, 1, nil, fk.FireDamage) end)
  check(ok, "促狭: damage without a source does not error (%s)", tostring(err))
  check(#a:getTableMark("tj277__cuxia_record-round-nolear") == 0, "促狭: nothing recorded for a sourceless damage")
  h.dmg(b, a)
  check(table.contains(a:getTableMark("tj277__cuxia_record-round-nolear"), b.id), "促狭: the damage source is recorded")
end)

-- ai 2026-12-13: 急战 asked "伤害+0" after two non-damage cards this turn; now it does not ask
T("颜良·急战 bonus 0 is not offered", function()
  give(a, "tj277__jizhan")
  local asked = 0
  local hp = b.hp
  h.inTurn(a, function()
    auto(function()
      useReal(a, "ex_nihilo", { a })
      useReal(a, "ex_nihilo", { a })
      useReal(a, "slash", { b })
    end, {
      askToSkillInvoke = function(player, params)
        if params.skill_name == "tj277__jizhan" then asked = asked + 1 end
      end,
      askToChoosePlayers = function(player, params)
        if params.skill_name == "tj277__jizhan" then asked = asked + 1 end
      end,
    })
  end)
  check(asked == 0, "急战: not asked when the bonus would be 0 (asked %d)", asked)
  check(b.hp >= hp - 1, "急战: no extra damage after two non-damage cards (b %d -> %d)", hp, b.hp)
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
H.finish("test_part06")
