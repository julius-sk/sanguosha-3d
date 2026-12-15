-- part09 的行为测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part09.lua [序号,序号...]
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local U = dofile "packages/tujian/test/helpers.lua"

-- 登记检查：每个武将、每个技能都有名字和描述
local count_s = 0
for _, name in ipairs(LISTS.part09) do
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
printf("part09: %d generals, %d skills registered", #LISTS.part09, count_s)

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


local Z = require "packages.tujian.pkg.part09.zcp_util"
local function printed(name, suit, num) return room:printCard(name, suit, num).id end

T("张昌蒲工具：分组 / 24 点 / 德扑", function()
  local ids = { printed("slash", Card.Spade, 3), printed("slash", Card.Spade, 5), printed("jink", Card.Heart, 8), printed("jink", Card.Heart, 13) }
  local rest, g1, g2 = Z.bestSplit(ids)
  check(#rest == 1 and #g1 + #g2 == 3, "bestSplit: 3+5=8 uses three cards, 13 left (%d rest)", #rest)
  local used, left = Z.best24(ids)
  check(#used == 4 and #left == 0, "best24: 3,5,8,13 -> uses all four (%d)", #used)
  local u2 = Z.best24({ printed("slash", Card.Spade, 1), printed("slash", Card.Spade, 1), printed("slash", Card.Spade, 1), printed("slash", Card.Spade, 1) })
  check(#u2 == 0, "best24: 1,1,1,1 cannot make 24 (%d)", #u2)
  check(Z.can24({ 8, 3, 8, 3 }), "can24: 8/(3-8/3) = 24 needs fractions")
  local flush = Z.bestHand({ printed("slash", Card.Heart, 2), printed("slash", Card.Heart, 9), printed("slash", Card.Heart, 5),
    printed("slash", Card.Heart, 11), printed("slash", Card.Heart, 7) })
  local pair = Z.bestHand({ printed("slash", Card.Spade, 9), printed("slash", Card.Heart, 9), printed("slash", Card.Club, 5),
    printed("slash", Card.Heart, 11), printed("slash", Card.Diamond, 7) })
  check(flush[1] == 5 and pair[1] == 1 and Z.cmp(flush, pair) > 0, "poker: flush beats a pair")
  local wheel = Z.bestHand({ printed("slash", Card.Spade, 1), printed("slash", Card.Heart, 2), printed("slash", Card.Club, 3),
    printed("slash", Card.Heart, 4), printed("slash", Card.Diamond, 5) })
  check(wheel[1] == 4 and wheel[2] == 5, "poker: A-2-3-4-5 is a five-high straight")
end)

T("谋张昌蒲·严教（分组）", function()
  give(a, "tj054__yanjiao")
  local n = hand(a) + hand(b)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj054__yanjiao", {}, {}) end, {
      askToChoice = function(player, params) if params.skill_name == "tj054__yanjiao" then return "tj054__yanjiao_split" end end,
      askToChoosePlayers = function() return { b } end,
    })
  end)
  local got = hand(a) + hand(b)
  check(got >= n, "严教①: cards were split between the two (%d -> %d)", n, got)
  check(#room.processing_area == 0, "严教: nothing left in processing")
end)

T("谋张昌蒲·严教（24点）", function()
  give(a, "tj054__yanjiao")
  take(b, function() return true end, 6)
  for _, num in ipairs{ 1, 1, 1, 1 } do
    local id = printed("slash", Card.Spade, num)
    room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, "test")
    table.removeOne(room.draw_pile, id) table.insert(room.draw_pile, 1, id)
  end
  local hb = hand(b)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj054__yanjiao", {}, {}) end, {
      askToChoice = function(player, params) if params.skill_name == "tj054__yanjiao" then return "tj054__yanjiao_24" end end,
      askToChoosePlayers = function() return { b } end,
    })
  end)
  check(b.hp == 19, "严教②: no way to make 24 -> the target loses 1 hp (%d)", b.hp)
  check(hand(b) == hb - 4, "严教②: and discards as many cards as were left over (%d -> %d)", hb, hand(b))
  local bottom = table.slice(room.draw_pile, #room.draw_pile - 3, #room.draw_pile + 1)
  check(table.every(bottom, function(id) return Fk:getCardById(id).number == 1 end), "严教②: leftovers go to the bottom of the pile")
end)

T("谋张昌蒲·严教（声明24点）", function()
  give(a, "tj054__yanjiao")
  if b.id < 0 then printf("b is a robot: the declared path is skipped (auto best24)") end
  h.clear(b)
  local ids = {}
  for _, num in ipairs{ 3, 8, 13, 1 } do
    local id = printed("slash", Card.Spade, num)
    room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, "test")
    table.removeOne(room.draw_pile, id) table.insert(room.draw_pile, 1, id)
    table.insert(ids, id)
  end
  local tries = 0
  h.inTurn(a, function()
    auto(function() h.act(a, "tj054__yanjiao", {}, {}) end, {
      askToChoice = function(player, params) if params.skill_name == "tj054__yanjiao" then return "tj054__yanjiao_24" end end,
      askToChoosePlayers = function() return { b } end,
      askToChooseCards = function(player, params)
        if params.skill_name ~= "tj054__yanjiao" then return end
        tries = tries + 1
        local cards = params.flag.card_data[1][2]
        local function byNum(n) return table.find(cards, function(i) return Fk:getCardById(i).number == n end) end
        if tries == 1 then return { byNum(13), byNum(1) } end -- 13,1 算不出 24
        return { byNum(3), byNum(8) } -- 3×8
      end,
    })
  end)
  if b.id >= 0 then
    check(tries == 2, "严教②: a wrong declaration is rejected and asked again (%d)", tries)
    check(b.hp == 19, "严教②: two cards left over -> b loses 1 hp")
  end
  -- b discards as many cards as were left over (2), which can include the card it just picked, so only check a
  check(hand(a) >= 1, "严教②: a gets one of the used cards (%d)", hand(a))
end)

T("谋张昌蒲·训谏", function()
  give(a, "tj054__xunjian|tj054__yanjiao")
  take(a, function() return true end, 3)
  take(b, function() return true end, 3)
  local n = hand(a)
  h.inTurn(b, function()
    auto(function() h.dmg(b, a) end)
    check(#a:getPile("$tj054__xunjian_poker") == 2 and #b:getPile("$tj054__xunjian_poker") == 2, "训谏: both set two cards aside")
    local hp = a.hp
    h.dmg(c, a)
    check(a.hp == hp, "训谏: the next damage this turn is prevented (%d)", a.hp)
  end)
  check(a:getMark("@tj054__yanjiao") >= 1, "训谏: next 严教 reveals more cards")
  check(#a:getPile("$tj054__xunjian_poker") == 0 and #b:getPile("$tj054__xunjian_poker") == 0, "训谏: the poker cards are used up at turn end")
  local diff = a:getMark("@tj054__xunjian_maxcards") + b:getMark("@tj054__xunjian_maxcards")
  printf("训谏: a maxcards mark %d, b %d, fish a %d b %d", a:getMark("@tj054__xunjian_maxcards"), b:getMark("@tj054__xunjian_maxcards"),
    a:getMark("@tj02__yinyangfish"), b:getMark("@tj02__yinyangfish"))
end)

T("界于吉·爻疑/蛊惑（无人质疑）", function()
  give(a, "tj284__yaoyi|tj284__guhuo|tj284__qianhuan")
  take(a, function(cd) return cd.trueName == "jink" end, 2)
  auto(function() h.trig(fk.RoundStart, nil, RoundData:new{}) end)
  local BACK = "@@tj331__anxian-inhand"
  check(table.every(a:getCardIds("h"), function(id) return Fk:getCardById(id):getMark(BACK) ~= 0 end), "爻疑: all hand cards are face down at round start")
  local id = a:getCardIds("h")[1]
  h.inTurn(a, function()
    auto(function()
      room:handleUseCardReply(a, { card = { skill = "tj284__guhuo", subcards = { id } }, targets = { b.id }, interaction_data = "slash" })
    end, {
      askToJointChoice = function(player, params)
        local r = {} for _, p in ipairs(params.players) do r[p] = "tj284__noquestion" end return r
      end,
    })
  end)
  check(b.hp == 19, "蛊惑: unquestioned 杀 resolves (b %d)", b.hp)
end)

T("界于吉·蛊惑（质疑：真/假）", function()
  give(a, "tj284__guhuo")
  local BACK = "@@tj331__anxian-inhand"
  -- 真：把一张【闪】声称为红桃【杀】——花色相同则为真（闪多为红色，挑红桃）
  local id = take(a, function(cd) return cd.trueName == "jink" and cd.suit == Card.Heart end)
  room:setCardMark(Fk:getCardById(id), BACK, 1)
  take(c, function() return true end, 2)
  h.inTurn(a, function()
    auto(function()
      room:handleUseCardReply(a, { card = { skill = "tj284__guhuo", subcards = { id } }, targets = { b.id }, interaction_data = "slash" })
    end, {
      askToChoice = function(player, params) if params.skill_name == "tj284__guhuo" then return "log_heart" end end,
      askToJointChoice = function(player, params)
        local r = {} for _, p in ipairs(params.players) do r[p] = p == c and "tj284__question" or "tj284__noquestion" end return r
      end,
    })
  end)
  check(b.hp == 19, "蛊惑真: the card resolves (b %d)", b.hp)
  check(c.hp == 19 and hand(c) == 1 and c:hasSkill("tj284__chanyuan"), "蛊惑真: questioner discards, loses 1 hp and gets 缠怨 (hp %d, hand %d)", c.hp, hand(c))
  -- 假：把一张黑桃【闪】声称为红桃【桃】以外的牌——用梅花【杀】声称红桃【无中生有】
  h.reset()
  give(a, "tj284__guhuo")
  local id2 = take(a, function(cd) return cd.trueName == "slash" and cd.suit == Card.Club end)
  room:setCardMark(Fk:getCardById(id2), BACK, 1)
  local n = hand(a)
  h.inTurn(a, function()
    auto(function()
      room:handleUseCardReply(a, { card = { skill = "tj284__guhuo", subcards = { id2 } }, targets = {}, interaction_data = "ex_nihilo" })
    end, {
      askToChoice = function(player, params) if params.skill_name == "tj284__guhuo" then return "log_heart" end end,
      askToJointChoice = function(player, params)
        local r = {} for _, p in ipairs(params.players) do r[p] = "tj284__question" end return r
      end,
    })
  end)
  check(hand(a) == n - 1, "蛊惑假: the card is void, no draw (%d -> %d)", n, hand(a))
  check(room:getCardArea(id2) == Card.DiscardPile, "蛊惑假: the card goes to the discard pile")
end)

T("界于吉·千幻 / 缠怨", function()
  give(a, "tj284__qianhuan")
  take(b, function() return true end, 2)
  local n = hand(a)
  h.inTurn(a, function()
    auto(function() useReal(a, "slash", { c }) end) -- 阳状态但不是背置牌：不发动
    check(hand(a) == n, "千幻阳: a normal card does not trigger the yang side")
  end)
  -- 缠怨
  h.reset()
  give(c, "tj284__chanyuan|tj008__qingguo")
  room:setPlayerMark(c, "tj284__chanyuan_src", a.id)
  room:setPlayerProperty(c, "hp", 1)
  check(not c:hasSkill("tj008__qingguo"), "缠怨: other skills are invalid at 1 hp")
  room:setPlayerProperty(c, "hp", 5)
  check(c:hasSkill("tj008__qingguo"), "缠怨: valid again above 1 hp")
  auto(function() h.inTurn(c, function()
    h.act(c, "tj284__chanyuan", {}, {}, "tj008__qingguo")
  end) end)
  check(c.hp == 4, "缠怨: loses 1 hp at own turn start (%d)", c.hp)
  check(a:hasSkill("tj008__qingguo") and not c:hasSkill("tj008__qingguo") and not c:hasSkill("tj284__chanyuan"),
    "缠怨: gives a skill to 于吉 and loses 缠怨")
end)

T("谋秦宓·专对/天辩", function()
  give(a, "tj157__zhuandui|tj157__tianbian")
  take(a, function(cd) return cd.number == 13 end)
  take(b, function(cd) return cd.number <= 3 end)
  local n = hand(a)
  h.inTurn(a, function()
    auto(function() useReal(a, "slash", { b }) end, {
      askToSkillInvoke = function(player, params) if params.skill_name == "tj157__tianbian" and params.prompt == "#tianbian-invoke" then return false end end,
    })
  end)
  check(b.hp <= 19, "专对: slash hits after winning (b %d)", b.hp)
end)

T("smoke: 界孙鲁班/谋曹真曹休/谋诸葛瞻", function()
  give(a, "tj222__zenhui|tj222__jiaojin")
  give(b, "tj090__jingqi|tj090__duyu")
  give(c, "tj160__zhongwang|tj160__fuyin")
  for _, p in ipairs{ a, b, c, d } do take(p, function() return true end, 3) end
  auto(function()
    h.inTurn(a, function() useReal(a, "slash", { d }) end)
    h.inTurn(b, function() useReal(b, "slash", { a }) end)
    h.inTurn(c, function() useReal(d, "slash", { c }) end, Player.Draw)
  end)
end)

T("smoke: 吴范/乐周妃/神张飞", function()
  give(a, "tj259__tianyun|tj259__yuyan")
  give(b, "tj245__lingkong|tj245__xianshu|tj245__housheng")
  give(c, "tj369__shencai|tj369__xunshi")
  for _, p in ipairs{ a, b, c, d } do take(p, function() return true end, 3) end
  auto(function()
    h.trig(fk.GameStart, nil, {})
    h.inRound(function()
      h.inTurn(a, function() h.dmg(a, d) end)
      h.inTurn(b, function() h.act(b, "tj245__xianshu", { b:getCardIds("h")[1] }, { d }) h.dmg(d, b) end)
      h.inTurn(c, function() h.act(c, "tj369__shencai", {}, { d }) end)
    end)
  end)
end)

T("smoke: 谋步骘/来莺儿", function()
  give(a, "tj231__hongde|tj231__dingpan")
  give(b, "tj337__xiaowu|tj337__huaping")
  for _, p in ipairs{ a, b, c, d } do take(p, function() return true end, 3) end
  auto(function()
    h.inRound(function()
      h.inTurn(a, function() a:drawCards(2, "test") end)
      h.inTurn(c, function() useReal(c, "slash", { d }) end)
      h.inTurn(b, function() h.act(b, "tj337__xiaowu", {}, { a, c }) end)
    end)
    room:setPlayerProperty(d, "hp", 1)
    h.dmg(b, d, 2)
  end)
end)

T("凌操·独锋（共用阴阳鱼）", function()
  give(a, "tj240__dufeng")
  h.inTurn(a, function() auto(function() useReal(a, "slash", { b }) end) end)
  check(a:getMark("@tj02__yinyangfish") >= 1 and a:hasSkill("tj02__yinyangfish&"), "独锋: dealing damage gives the shared 阴阳鱼")
end)

-- 以下四个技能靠弹窗选牌名 / 花色（interaction），乱打电脑选不了，对局里从不发动，在这里单独验证（games 2026-12-13）
T("谋关羽·倨傲（选【杀】）", function()
  give(a, "tj097__juao")
  local id = take(a, function() return true end)
  local before = 0
  for _, p in ipairs{ b, c, d } do before = before + p.hp end
  h.inTurn(a, function() auto(function() h.act(a, "tj097__juao", { id }, {}, "slash") end) end)
  local after = 0
  for _, p in ipairs{ b, c, d } do after = after + p.hp end
  check(table.contains(room.discard_pile, id), "倨傲: the cost card is discarded")
  check(after < before, "倨傲: the virtual slash dealt damage (%d -> %d)", before, after)
end)

-- games2 2026-12-13：攻击范围内没有合法目标时（弃的是武器 / 火攻而范围内都没手牌），askToChoosePlayers 报 limits error
T("谋关羽·倨傲（范围内无合法目标不报错）", function()
  give(a, "tj097__juao")
  for _, p in ipairs(room.players) do h.strip(p) end
  local id = take(a, function() return true end)
  -- 测试里 askToChoosePlayers 由 auto 接管、不会触发引擎的上下限断言，这里自己查参数
  local bad = 0
  h.inTurn(a, function() auto(function() h.act(a, "tj097__juao", { id }, {}, "fire_attack") end, {
    askToChoosePlayers = function(player, params)
      if params.skill_name == "tj097__juao" and (params.max_num or 0) < (params.min_num or 0) then bad = bad + 1 end
    end,
  }) end)
  check(bad == 0, "倨傲: no legal target in range -> no target prompt with max < min (%d)", bad)
  check(table.contains(room.discard_pile, id), "倨傲: the cost card is still discarded")
end)

T("乐祢衡·思锐（【闪】当【杀】，无距离限制）", function()
  give(a, "tj318__sirui")
  local id = take(a, h.named("jink"))
  h.inTurn(a, function() auto(function() h.act(a, "tj318__sirui", { id }, { d }, "slash") end) end)
  check(d.hp == 19, "思锐: a 1-character card used as 杀 on a far target (d hp %d)", d.hp)
end)

T("木鹿大王·咒法（雷电伤害）", function()
  give(a, "tj349__zhoufa")
  local id = take(a, function(cd) return cd.type ~= Card.TypeBasic end)
  b:setChainState(true) c:setChainState(true)
  h.inTurn(a, function() auto(function() h.act(a, "tj349__zhoufa", { id }, { b }, "slash") end) end)
  check(b.hp == 19 and c.hp == 19, "咒法: thunder damage spreads along the chain (b %d, c %d)", b.hp, c.hp)
end)

T("威马超·众讨（X+1 种花色）", function()
  give(a, "tj308__zhongtao")
  room:setPlayerProperty(a, "hp", 19)
  local n = hand(a)
  h.inTurn(a, function() auto(function() h.act(a, "tj308__zhongtao", {}, {}, { "heart", "spade" }) end) end)
  local suits = {}
  for _, id in ipairs(a:getCardIds("h")) do suits[Fk:getCardById(id):getSuitString()] = true end
  check(hand(a) == n + 2 and suits.heart and suits.spade, "众讨: lost 1 hp -> one heart and one spade (%d -> %d)", n, hand(a))
end)

-- regression (games 2026-12-13): the ChoicesStrategy of 守勋/滤心 read the prompt from ai.data[2] (that is
-- all_choices, a table) and crashed with "attempt to call a nil value (method 'split')". The prompt is ai.data[6].
T("AI 回归：守勋 / 滤心 的选项策略读 prompt", function()
  local function choicesThink(skill, player, choices, prompt)
    local strat = Fk.skills[skill]:getSkeleton().ai_strategies[Fk.Ltk.AI.ChoicesStrategy][1]
    local fake = {
      player = player, room = room,
      data = { choices, choices, { 1, 1 }, false, skill, prompt },
      isFriend = function(_, p) return p == a or p == b end,
      isEnemy = function(_, p) return p ~= a and p ~= b end,
    }
    local ok, ret = pcall(strat.think, strat, fake)
    return ok, ret
  end
  local ok, ret = choicesThink("tj226__shouxun", b, { "tj226__shouxun_draw", "tj226__shouxun_offset:" .. a.id },
    "#tj226__shouxun-choice:" .. a.id)
  check(ok and type(ret) == "table" and type(ret[1]) == "string", "守勋 AI choice runs (%s)", tostring(ok and ret[1] or ret))
  ok, ret = choicesThink("tj366__lvxin", a, { "tj366__lvxin_draw:::1", "tj366__lvxin_discard:::1" }, "#tj366__lvxin-choice::" .. b.id)
  check(ok and type(ret) == "table" and ret[1] == "tj366__lvxin_draw:::1", "滤心 AI: friend target draws (%s)", tostring(ok and ret[1] or ret))
  ok, ret = choicesThink("tj366__lvxin", a, { "tj366__lvxin_draw:::1", "tj366__lvxin_discard:::1" }, "#tj366__lvxin-choice::" .. c.id)
  check(ok and type(ret) == "table" and ret[1] == "tj366__lvxin_discard:::1", "滤心 AI: enemy target discards (%s)", tostring(ok and ret[1] or ret))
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
H.finish("test_part09")
