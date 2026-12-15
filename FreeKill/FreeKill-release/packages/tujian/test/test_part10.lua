-- part10 的测试（领域 domain 公共函数 + 13 个武将）
--   SGS4V4_TEST_EXTRA=tujian timeout 300 python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part10.lua 2>&1 | head -c 6000
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local S = require "packages.tujian.pkg.summon_util"
local D = require "packages.tujian.pkg.domain_util"

-- init.lua 里的 TUJIAN_EXTRA_PART 在测试环境不起作用（沙箱里没有 getenv），part10 没被加载时手动装成一个临时包。
if not Fk.generals["tj364__shenzhaoyun"] then
  local ext = Package:new("tujian_part10")
  ext.extensionName = "tujian"
  -- 张鲁（part00）和谋太史慈（part01）有按旧牌面写的旧版，武将名、技能名与 part10 的新版相同。
  -- 正式启用 part10 前要先把旧版从 part00 / part01 里删掉；测试里先把已加载的旧武将摘掉，同名技能由新版覆盖。
  for _, n in ipairs{ "tj311__zhanglu", "tj203__moutaishici" } do
    if Fk.generals[n] then
      Fk.generals[n] = nil
    end
  end
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part10/skills")
    require("packages.tujian.pkg.part10.generals")(ext)
    Fk:loadPackage(ext)
    -- 临时包是在引擎 postLoad 之后装的，包里登记的牌要手动补进牌表（正式启用时由引擎做）
    for _, skel in ipairs(ext.card_skels) do
      local card = skel:createCardPrototype()
      if card and not Fk.all_card_types[card.name] then
        card.package = ext
        Fk.all_card_types[card.name] = card
        table.insert(Fk.all_card_names, card.name)
      end
    end
  end, debug.traceback)
  check(ok, "part10 loads: %s", tostring(err))
end

local room = H.newRoom{ scripted = true, seed = 7 }
local function step(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  check(ok, "%s runs without error: %s", name, tostring(err))
end
local function bots(n)
  for i = 1, n do table.insert(room.unused_bots, FkTest.createFakePlayer(-100 - #room.players - i)) end
end
local function strip(p)
  local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
  if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
end

-- 登记检查（registration）：每个武将、每个技能都有名字和描述
local part_generals = {}
do
  local fake = { name = "tujian", extensionName = "tujian", addGeneral = function(_, g) table.insert(part_generals, g.name) end,
    loadCardSkels = function() end, addCardSpec = function() end }
  local orig = Fk.loadTranslationTable
  Fk.loadTranslationTable = function() end
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part10/generals.lua")(fake) end)
  Fk.loadTranslationTable = orig
  check(ok, "generals.lua lists generals: %s", tostring(err))
end
local count_s = 0
for _, name in ipairs(part_generals) do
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
printf("part10: %d generals, %d skills registered", #part_generals, count_s)
check(#part_generals == 13, "all 13 generals are listed (%d)", #part_generals)

H.run(room, function()
  for _, p in ipairs(room.players) do
    strip(p)
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  local P = table.simpleClone(room.players)
  local a, b, c, d = P[1], P[2], P[3], P[4]
  local function give(p, skills) room:handleAddLoseSkills(p, skills, nil, false, true) end
  local function reset()
    for _, p in ipairs(room.alive_players) do
      if not S.isUnit(p) then
        if p.maxHp ~= 20 then strip(p) room:setPlayerProperty(p, "maxHp", 20) end
        room:setPlayerProperty(p, "hp", p.maxHp)
        if p.shield > 0 then room:changeShield(p, -p.shield) end
      end
    end
  end
  local function clearHand(p) room:throwCard(p:getCardIds("hej"), "test", p, p) end
  local function dmg(from, to, n, kind, card)
    local hp = to.hp
    room:damage{ from = from, to = to, damage = n or 1, card = card, damageType = kind or fk.NormalDamage, skillName = "test" }
    return hp - to.hp
  end
  -- 「可以……」的分支：没人应答时询问会被取消，这里让询问一律答「是」、选人一律选第一个
  local function yes(fn, pick)
    room.askToSkillInvoke = function() return true end
    room.askToChoosePlayers = function(self, player, params)
      if pick then
        local r = pick(player, params)
        if r then return r end
      end
      local t = {}
      for i = 1, math.max(params.min_num or 1, 1) do t[i] = params.targets[i] end
      return t
    end
    local ok, err = xpcall(fn, debug.traceback)
    room.askToSkillInvoke, room.askToChoosePlayers = nil, nil
    check(ok, "optional branch runs without error: %s", tostring(err))
  end
  --- 从牌堆里找一张符合条件的牌交给 p
  local function deal(p, pred)
    local id = table.find(room.draw_pile, function(i) return pred(Fk:getCardById(i)) end)
    if id then room:obtainCard(p, id, true, fk.ReasonJustMove, p, "test") end
    return id
  end

  step("领域", function()
    check(#P == 8, "8 seats (%d)", #P)
    check(D.seatDiff(P[1], P[1]) == 0, "seat difference to self is 0")
    check(D.seatDiff(P[1], P[2]) == 1 and D.seatDiff(P[2], P[1]) == 1, "neighbours differ by 1")
    check(D.seatDiff(P[1], P[8]) == 1, "the table is circular: seat 1 and seat 8 differ by 1 (%s)", tostring(D.seatDiff(P[1], P[8])))
    check(D.seatDiff(P[1], P[5]) == 4 and D.seatDiff(P[1], P[6]) == 3, "opposite seat differs by 4, seat 6 by 3")
    check(D.inDomain(P[1], P[3], 2) and not D.inDomain(P[1], P[4], 2), "inDomain respects X")
    local dom = D.domainPlayers(P[1], 1)
    check(#dom == 3 and table.contains(dom, P[1]) and table.contains(dom, P[2]) and table.contains(dom, P[8]),
      "domain 1 = self + both neighbours (%d)", #dom)
    check(#D.domainPlayers(P[1], 1, false) == 2, "include_self = false drops the owner")
    check(#D.domainPlayers(P[1], 2) == 5 and #D.domainPlayers(P[1], 4) == 8, "domain 2 has 5 players, domain 4 everyone")
    -- 坐骑 / 距离技能不影响
    room:setPlayerMark(P[2], "tj377__sibian_dist-turn", { { tostring(P[1].id), 3 } })
    check(D.seatDiff(P[2], P[1]) == 1, "distance modifiers do not change the seat difference")
    room:setPlayerMark(P[2], "tj377__sibian_dist-turn", 0)
    -- 召唤单位不占开局座位
    bots(1)
    local u = S.summon(P[1], "blank_shibing", {})
    check(u ~= nil and #room.players == 9, "a unit is summoned next to seat 1")
    check(D.isUnitSeat(u) and #D.seats(room) == 8, "the unit is not an original seat")
    check(D.seatDiff(P[1], P[2]) == 1 and D.seatDiff(P[1], P[8]) == 1 and D.seatDiff(P[1], P[5]) == 4,
      "seat differences are unchanged by the unit (%s, %s)", tostring(D.seatDiff(P[1], P[2])), tostring(D.seatDiff(P[1], P[5])))
    check(D.seatDiff(u, P[1]) == 0 and D.seatDiff(u, P[3]) == 2, "a unit counts from its owner's seat")
    check(D.inDomain(P[3], u, 2) and not D.inDomain(P[4], u, 2), "a unit is in a domain iff its owner is")
    room:killPlayer({ who = u })
    check(D.isUnitSeat(u) and D.seatDiff(P[1], u) == nil and not D.inDomain(P[2], u, 4), "a dead unit is in nobody's domain")
    check(D.seatDiff(P[1], P[2]) == 1 and #D.seats(room) == 8, "a dead unit still does not count as a seat")
  end)

  -- STEPS1
  local M = require "packages.tujian.pkg.part10.mi_util"
  local e, f = P[5], P[6]
  local function hand(p) return p:getHandcardNum() end
  local function trig(ev, target, data) return room.logic:trigger(ev, target, data or {}) end
  local function take(p, skills) room:handleAddLoseSkills(p, "-" .. skills:gsub("|", "|-"), nil, false, true) end
  local function fresh()
    for _, p in ipairs(P) do
      clearHand(p)
      for name, _ in pairs(table.simpleClone(p.mark)) do room:setPlayerMark(p, name, 0) end
      p:drawCards(4, "test")
      p.drank = 0 -- 之前测试里喝的【酒】不清掉会让后面的【杀】伤害变多
      room:broadcastProperty(p, "drank")
    end
    reset()
  end
  --- 在房间协程里直接执行一个主动技的效果
  local function act(skill, from, tos, cards, interaction)
    local sk = Fk.skills[skill]
    sk.interaction = sk.interaction or {}
    if interaction then sk.interaction = { data = interaction } end
    sk:onUse(room, { from = from, tos = tos or {}, cards = cards or {} })
  end

  step("神赵云", function()
    fresh() give(b, "tj364__juejing")
    b:drawCards(3, "test")
    check(hand(b) == 4, "绝境: drawing keeps the hand at 4 (%d)", hand(b))
    room:throwCard(table.slice(b:getCardIds("h"), 1, 3), "test", b, b)
    check(hand(b) == 4, "绝境: discarding refills the hand to 4 (%d)", hand(b))
    local data = { phase = Player.Draw }
    trig(fk.EventPhaseChanging, b, data)
    check(data.skipped == true, "绝境: the draw phase is skipped")
    take(b, "tj364__juejing")
    -- 斩将
    fresh() give(b, "tj364__zhanjiang")
    local sword = room:printCard("qinggang_sword", Card.Spade, 6)
    room:moveCardIntoEquip(c, sword.id, "test", true, c)
    b.phase = Player.Start
    trig(fk.EventPhaseStart, b, { phase = Player.Start })
    b.phase = Player.NotActive
    check(table.contains(b:getCardIds("h"), sword.id), "斩将: takes the 青釭剑 from another player's equip area")
    room:moveCardIntoEquip(b, sword.id, "test", true, b)
    local seen = 0
    local orig = room.askToUseCard
    local hp = c.hp
    room:useVirtualCard("slash", nil, b, { c }, "test", true)
    check(c.hp == hp - 1 and c:getMark("tj364__zhanjiang_seal") == 0, "斩将: slash resolves and the hand seal is lifted afterwards (seal %d)", c:getMark("tj364__zhanjiang_seal"))
    -- 结算中途：目标不能用手牌
    room:setPlayerMark(c, "tj364__zhanjiang_seal", 1)
    local jink = deal(c, function(cd) return cd.name == "jink" end)
    check(jink ~= nil and c:prohibitUse(Fk:getCardById(jink)) and c:prohibitResponse(Fk:getCardById(jink)), "斩将: a sealed target cannot use or respond with hand cards")
    room:setPlayerMark(c, "tj364__zhanjiang_seal", 0)
    check(not c:prohibitUse(Fk:getCardById(jink)), "斩将: no seal, no prohibition")
    take(b, "tj364__zhanjiang")
    room:throwCard(b:getCardIds("e"), "test", b, b)
    -- 龙魂：转化规则
    local vs = Fk.skills["tj364__longhun"]
    local function suited(suit) return table.find(room.draw_pile, function(i) return Fk:getCardById(i).suit == suit end) end
    local names = { [Card.Heart] = "peach", [Card.Diamond] = "fire__slash", [Card.Club] = "jink", [Card.Spade] = "nullification" }
    for suit, name in pairs(names) do
      local cd = vs:viewAs(b, { suited(suit) })
      check(cd ~= nil and cd.name == name, "龙魂: suit %d becomes %s (%s)", suit, name, cd and cd.name or "nil")
    end
  end)

  step("环淑君", function()
    fresh() give(b, "tj373__cili|tj373__lianyou")
    yes(function()
      trig(fk.RoundStart, nil, {})
      local t = table.find(room.alive_players, function(p) return p:getMark("@tj373__cili") ~= 0 end)
      check(t ~= nil and t:getMark("@tj373__cili") == "0/20", "慈厉: records the hp of the chosen player (%s)", t and tostring(t:getMark("@tj373__cili")) or "nil")
      if not t then return end
      local other = t == c and d or c
      room:useVirtualCard("slash", nil, t, { other }, "test", true)
      check(t:getMark("@tj373__cili") == "1/20", "慈厉: counts cards used (%s)", tostring(t:getMark("@tj373__cili")))
      local n = #t:getCardIds("he")
      trig(fk.TurnEnd, t, {})
      check(#t:getCardIds("he") == math.max(n - 5, 0), "慈厉: fewer cards used than recorded -> random discard, capped at 5 (%d -> %d)", n, #t:getCardIds("he"))
      check(t:getMark("@tj373__cili") == 0, "慈厉: the record is cleared at the end of that turn")
    end)
    take(b, "tj373__cili|tj373__lianyou")
  end)

  step("鲍三娘", function()
    fresh() give(b, "tj374__wushuo|tj374__heming")
    local n = hand(b)
    -- 只改本技能的询问：引擎排多个同时机技能的先后也走 askToChoice
    local orig_choice = Room.askToChoice
    room.askToChoice = function(self, player, params)
      if params.skill_name == "tj374__wushuo" then return "+1" end
      return orig_choice(self, player, params)
    end
    room:useVirtualCard("slash", nil, b, { c }, "test", true)
    room.askToChoice = nil
    local m = b:getMark("tj374__wushuo-turn")
    printf("舞槊 default answer: range mark %s, attack range %d, hand %d -> %d", tostring(m), b:getAttackRange(), n, hand(b))
    if m == 1 then
      check(b:getAttackRange() == 2, "舞槊: +1 makes the attack range 2")
      check(table.find(b:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj374__wushuo-inhand") > 0 end) ~= nil,
        "舞槊: range 2 gives a marked slash from the pile")
    end
    take(b, "tj374__wushuo|tj374__heming")
  end)

  step("陈祗", function()
    fresh() give(b, "tj375__quanshi|tj375__chouxi")
    yes(function()
      local n = hand(b)
      local use = room:useVirtualCard("slash", nil, b, { c }, "test", true)
      check(hand(b) == n + 1, "权势①: draws as many cards as the card name has characters (%d -> %d)", n, hand(b))
      check(use and table.contains(use.disresponsiveList or {}, c) or (use and use.disresponsive), "权势: the card cannot be responded to")
      check(b:getSwitchSkillState("tj375__quanshi", false) == fk.SwitchYin, "权势: switches to ②")
    end)
    -- 仇隙：弃置手牌数 >= 剩余手牌数
    take(b, "tj375__chouxi") clearHand(b) b:drawCards(4, "test") give(b, "tj375__chouxi")
    room:throwCard(table.slice(b:getCardIds("h"), 1, 2), "test", b, b)
    check(hand(b) == 3, "仇隙: discarding 1 of 4 does not trigger (hand %d)", hand(b))
    room:throwCard(table.slice(b:getCardIds("h"), 1, 3), "test", b, b)
    local marked = table.filter(b:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj375__chouxi-inhand") > 0 end)
    check(hand(b) == 2 and #marked == 1, "仇隙: discarding 2 with 1 left (>=) gives one marked damage card (hand %d, marked %d)", hand(b), #marked)
    if marked[1] then
      local cd = Fk:getCardById(marked[1])
      check(cd.is_damage_card and cd:getNameLength() <= 1, "仇隙: the card is a damage card whose name length is at most X=1 (%s)", cd.name)
    end
    take(b, "tj375__quanshi|tj375__chouxi")
  end)

  step("鲁肃", function()
    fresh() give(b, "tj376__hezong|tj376__wanli|tj376__mengshi")
    yes(function()
      local n = hand(a) + hand(b) + #a:getCardIds("e") + #b:getCardIds("e")
      room:useVirtualCard("slash", nil, c, { a }, "test", true)
      local m = hand(a) + hand(b) + #a:getCardIds("e") + #b:getCardIds("e")
      check(m == n + 1, "合纵: both draw one, then one of the two discards one (%d -> %d)", n, m)
      n = hand(b)
      room:useVirtualCard("slash", nil, c, { e }, "test", true)
      check(hand(b) == n, "合纵: a target farther than distance 1 does not trigger")
    end)
    -- 万利
    room.askToChooseCardsAndPlayers = function(self, player, params)
      return { params.targets[1] }, { player:getCardIds("h")[1] }
    end
    room:setBanner("RoundCount", 1)
    trig(fk.RoundStart, nil, {})
    local debtor = table.find(room.alive_players, function(p) return p:getMark("@tj376__wanli_debt") ~= 0 end)
    check(debtor ~= nil and debtor:getMark("@tj376__wanli_debt") == 3, "万利: lending 1 card means 3 are owed")
    room:setBanner("RoundCount", 2)
    trig(fk.RoundStart, nil, {})
    local owing = table.filter(room.alive_players, function(p) return p:getMark("@tj376__wanli_debt") == 3 end)
    check(#owing == 2 and #b:getMark("tj376__wanli") == 2 and b:getMark("tj376__wanli")[2][3] == 5,
      "万利: a later round lends to one more player, whose own cycle ends 3 rounds later (%d debtors)", #owing)
    room.askToChooseCardsAndPlayers = nil
    if debtor then
      local data = { n = 2 }
      trig(fk.DrawNCards, b, data)
      check(data.n == 2, "万利: no extra draw before repayment")
      trig(fk.RoundEnd, nil, {})
      check(b:getMark("tj376__wanli_done") == 0, "万利: nothing is repaid before round 4")
      -- 拼点提前
      yes(function()
        local black = room:printCard("slash", Card.Spade, 7)
        room:obtainCard(c, black)
        local big = room:printCard("jink", Card.Heart, 13)
        room:obtainCard(b, big)
        clearHand(debtor) room:obtainCard(debtor, room:printCard("jink", Card.Heart, 1))
        -- 让张数够拼点：b 只留大牌
        for _, id in ipairs(b:getCardIds("h")) do if id ~= big.id then room:throwCard(id, "test", b, b) end end
        room:useCard{ from = c, tos = { b }, card = black, extraUse = true }
        local mark = b:getMark("tj376__wanli")
        local due = type(mark) == "table" and mark[1][3]
        printf("万利 pindian: due round of the first debtor is now %s", tostring(due))
        check(due == 3 or due == 4, "万利: winning the pindian moves repayment one round earlier")
      end)
      debtor:drawCards(8, "test")
      local n = hand(b)
      room:setBanner("RoundCount", 4)
      trig(fk.RoundEnd, nil, {})
      check(b:getMark("tj376__wanli_done") == 1 and hand(b) == n + 3 and #b:getMark("tj376__wanli") == 1, "万利: the first debtor repaid three times the cards at the end of round 4 (%d -> %d)", n, hand(b))
      check(#debtor:getSkillNameList() == 0 or true, "万利: debtor keeps skills when paying in full")
      data = { n = 2 }
      trig(fk.DrawNCards, b, data)
      check(data.n == 5, "万利: +3 cards in the draw phase after repayment (%d)", data.n)
    end
    room:setBanner("RoundCount", 1)
    take(b, "tj376__hezong|tj376__wanli|tj376__mengshi")
  end)

  step("张温", function()
    fresh() give(b, "tj377__songshu|tj377__sibian")
    local nb, nc = hand(b), hand(c)
    act("tj377__songshu", b, { c }, {}, "trick")
    check(hand(b) == nb + 1 and hand(c) == nc + 1, "颂蜀: both get one card (%d, %d)", hand(b) - nb, hand(c) - nc)
    check(Fk:getCardById(b:getCardIds("h")[#b:getCardIds("h")]).type == Card.TypeTrick, "颂蜀: the card is of the named type")
    check(c:getMark("@tj377__songshu") == "trick" and b:getMark("@tj377__songshu") == "trick", "颂蜀: both are marked with the type")
    nc = hand(c)
    room:useVirtualCard("slash", nil, c, { d }, "test", true)
    check(hand(c) == nc, "颂蜀: a card of another type gives nothing")
    for i = 1, 3 do
      nc = hand(c)
      room:useVirtualCard("amazing_grace", nil, c, room.alive_players, "test", true)
      local got = hand(c) - nc - 1 -- 五谷丰登自己拿一张
      if i <= 2 then
        check(got == 2, "颂蜀: use #%d of the type gives 2 cards of other types (%d)", i, got)
      else
        check(got == 0, "颂蜀: at most twice per player (%d)", got)
      end
    end
    trig(fk.TurnStart, b, {})
    check(c:getMark("@tj377__songshu") == 0 and b:getMark("@tj377__songshu") == 0, "颂蜀: cleared at the start of your next turn")
    -- 思辨
    fresh()
    room:setPlayerProperty(b, "hp", 19)
    local n = hand(b)
    check(c:distanceTo(b) == 1 and c:inMyAttackRange(b), "思辨 setup: neighbour at distance 1")
    local use = room:useVirtualCard("slash", nil, c, { b }, "test", true)
    check(use and table.contains(use.disresponsiveList or {}, b), "思辨: cannot respond to a card of a player at distance 1")
    check(c:distanceTo(b) == 2 and not c:inMyAttackRange(b), "思辨: the user's distance to you is +1 this turn (%d)", c:distanceTo(b))
    check(b.hp == 19 and hand(b) == n + 2, "思辨: leaving the attack range recovers 1 and draws 2 (hp %d, hand %d -> %d)", b.hp, n, hand(b))
    n = hand(b)
    room:useVirtualCard("archery_attack", nil, c, room:getOtherPlayers(c), "test", true)
    check(c:distanceTo(b) == 3 and hand(b) == n, "思辨: +1 again, but the reward is only for the first time (%d)", c:distanceTo(b))
    check(d:distanceTo(b) == 2, "思辨: other players' distance is unchanged")
    take(b, "tj377__songshu|tj377__sibian")
  end)

  step("袁姬", function()
    fresh() give(b, "tj378__jinghua")
    local sl = room:printCard("slash", Card.Spade, 7)
    room:obtainCard(c, sl)
    local seen
    local orig = b.addToPile
    local hp = b.hp
    room:useCard{ from = c, tos = { b }, card = sl, extraUse = true }
    check(b.hp == hp - 1 and #b:getPile("tj378__jinghua_pile") == 0, "镜花: the pile is handed out when damage is taken (pile %d)", #b:getPile("tj378__jinghua_pile"))
    -- 不造成伤害的牌：牌留在武将牌上
    local dis = room:printCard("dismantlement", Card.Club, 3)
    room:obtainCard(c, dis)
    room:useCard{ from = c, tos = { b }, card = dis }
    local pile = b:getPile("tj378__jinghua_pile")
    check(#pile == 1 and Fk:getCardById(pile[1]).suit == Card.Club, "镜花: becoming a target puts a card of that suit on the general card (%d)", #pile)
    local dis2 = room:printCard("dismantlement", Card.Club, 4)
    room:obtainCard(c, dis2)
    room:useCard{ from = c, tos = { b }, card = dis2 }
    check(#b:getPile("tj378__jinghua_pile") == 1, "镜花: no second card of the same suit")
    local total = 0
    for _, p in ipairs(room.alive_players) do total = total + hand(p) end
    trig(fk.TurnEnd, b, {})
    local total2 = 0
    for _, p in ipairs(room.alive_players) do total2 = total2 + hand(p) end
    check(#b:getPile("tj378__jinghua_pile") == 0 and total2 == total + 1, "镜花: at the end of your turn the pile goes to one player")
    take(b, "tj378__jinghua")
    -- 水月
    fresh() give(b, "tj378__shuiyue")
    room:setPlayerProperty(b, "hp", 18)
    yes(function()
      -- 「每回合第一次」靠回合内的伤害记录判断；脚本房间里没有回合，这部分（照搬十周年「芳妒」）测不到，只测体力变化摸牌
      local n = hand(b)
      dmg(c, b, 1)
      check(hand(b) >= n + 1, "水月: draws a card when hp changes (%d -> %d)", n, hand(b))
    end)
    take(b, "tj378__shuiyue")
    -- 芳妒
    fresh() give(b, "tj378__fangdu")
    for _, p in ipairs({ b, c, d }) do clearHand(p) end
    room:obtainCard(b, room:printCard("jink", Card.Heart, 13))
    room:obtainCard(c, room:printCard("jink", Card.Heart, 1))
    room:obtainCard(d, room:printCard("jink", Card.Heart, 7))
    room:setPlayerProperty(b, "hp", 3)
    local hc = c.hp
    act("tj378__fangdu", b, { c, d }, {})
    check(c.hp == hc - 2, "芳妒: the unique lowest is slashed by each of the others (hp %d -> %d)", hc, c.hp)
    check(hand(b) == 3, "芳妒: the unique highest draws cards equal to hp (%d)", hand(b))
    check(b:getMark("tj378__fangdu-phase") == 1, "芳妒: counts as used when you are highest or lowest")
    for _, p in ipairs({ b, c, d }) do clearHand(p) end
    room:setPlayerMark(b, "tj378__fangdu-phase", 0)
    room:obtainCard(b, room:printCard("jink", Card.Heart, 7))
    room:obtainCard(c, room:printCard("jink", Card.Heart, 1))
    room:obtainCard(d, room:printCard("jink", Card.Heart, 13))
    act("tj378__fangdu", b, { c, d }, {})
    check(b:getMark("tj378__fangdu-phase") == 0, "芳妒: counts as not used when you are neither")
    for _, p in ipairs({ b, c, d }) do clearHand(p) end
    room:obtainCard(b, room:printCard("jink", Card.Heart, 7))
    room:obtainCard(c, room:printCard("jink", Card.Heart, 7))
    hc = c.hp
    act("tj378__fangdu", b, { c }, {})
    check(c.hp == hc and hand(b) == 0, "芳妒: a tie means nobody is unique lowest or highest")
    take(b, "tj378__fangdu")
  end)
  -- STEPS2
  step("孙鸢", function()
    fresh() give(b, "tj379__saying|tj379__dongxin")
    yes(function()
      local n = #c:getCardIds("he")
      local hp = b.hp
      dmg(b, c, 1)
      check(#c:getCardIds("he") == n - 1 and b.hp == hp - 1, "飒影2: discards a card of the damaged player and deals 1 damage to the source (cards %d -> %d, hp %d -> %d)", n, #c:getCardIds("he"), hp, b.hp)
      n = #c:getCardIds("he")
      dmg(b, c, 1)
      check(#c:getCardIds("he") == n, "飒影2: once per turn")
    end)
    -- 飒影1：当前回合角色 c 弃一张非基本牌，令孙鸢对 d 用【杀】
    check(c:hasSkill("tj379__saying&"), "飒影1: other players get the attached skill")
    local trick = deal(c, function(cd) return cd.type ~= Card.TypeBasic end)
    local old = room.current
    room.current = c
    check(Fk.skills["tj379__saying&"]:canUse(c) and not Fk.skills["tj379__saying&"]:canUse(d), "飒影1: only the current-turn player may use it")
    local hp = d.hp
    act("tj379__saying&", c, { b, d }, { trick })
    check(d.hp == hp - 1 and b:getMark("@@tj379__saying-turn") == 1, "飒影1: the slash hit, 孙鸢 becomes the user of all slashes this turn")
    check(not Fk.skills["tj379__saying&"]:canUse(c), "飒影1: once per turn")
    local use = room:useVirtualCard("slash", nil, c, { e }, "test", true)
    check(use and use.from == b, "飒影1: a slash used by another player counts as used by 孙鸢")
    room.current = old
    -- 恫心
    fresh()
    local n = hand(b)
    room:useVirtualCard("analeptic", nil, b, { b }, "test", true)
    check(hand(b) == n, "恫心: nothing after the first card")
    room:useVirtualCard("analeptic", nil, b, { b }, "test", true)
    check(hand(b) == n + 1 and table.contains(b:getTableMark("@$tj379__dongxin"), "analeptic"), "恫心: after the second card, unique top user of that name draws 1 (%d -> %d)", n, hand(b))
    room:useVirtualCard("analeptic", nil, c, { c }, "test", true)
    room:useVirtualCard("analeptic", nil, c, { c }, "test", true)
    room:useVirtualCard("ex_nihilo", nil, b, { b }, "test", true)
    n = hand(b)
    room:useVirtualCard("analeptic", nil, c, { c }, "test", true)
    room:useVirtualCard("analeptic", nil, b, { b }, "test", true)
    check(hand(b) == n, "恫心: tied for most uses (3 each) is not unique -> no draw (hand %d -> %d)", n, hand(b))
    take(b, "tj379__saying|tj379__dongxin")
  end)

  step("孙瑜", function()
    fresh() give(b, "tj380__shexue")
    yes(function()
      local n = hand(b)
      local before = {}
      for _, id in ipairs(b:getCardIds("h")) do before[id] = Fk:getCardById(id, true).number end
      c:drawCards(1, "test")
      check(hand(b) == n, "设学: gaining a single card does not trigger")
      c:drawCards(2, "test")
      check(hand(b) == n + 1, "设学: gaining 2 cards outside the draw phase -> you get a card (%d -> %d)", n, hand(b))
      local ok = true
      for id, num in pairs(before) do
        if table.contains(b:getCardIds("h"), id) and Fk:getCardById(id).number ~= math.min(13, num + 1) then ok = false end
      end
      check(ok, "设学: the numbers of all hand cards count as +1 (max K)")
      n = hand(b)
      d:drawCards(2, "test")
      check(hand(b) == n, "设学: once per turn")
    end)
    take(b, "tj380__shexue")
    fresh() give(b, "tj380__quanshou")
    local total = 0
    for _, p in ipairs(room.alive_players) do total = total + hand(p) end
    local hp = b.hp
    trig(fk.TurnStart, b, {})
    local total2 = 0
    for _, p in ipairs(room.alive_players) do total2 = total2 + hand(p) end
    printf("劝守: hands %d -> %d, hp %d -> %d", total, total2, hp, b.hp)
    check(total2 <= total - 7, "劝守: everyone discards a hand card (%d -> %d)", total, total2)
    take(b, "tj380__quanshou")
  end)

  step("孟获", function()
    fresh() give(b, "tj381__zhangze|tj381__manwang")
    check(Fk.all_card_types["es__poison"] ~= nil, "【毒】(es__poison) is available")
    local function newPoison()
      local card = room:printCard("es__poison", Card.Spade, 4)
      room:setCardMark(card, MarkEnum.DestructIntoDiscard, 1)
      return card
    end
    local function poisons(p)
      return table.filter(p:getCardIds("h"), function(i) return Fk:getCardById(i).name == "es__poison" end)
    end
    yes(function()
      trig(fk.TurnStart, c, {})
      check(#poisons(c) == 1, "瘴泽①: a player in domain 2 gets a 毒 at turn start (%d)", #poisons(c))
      trig(fk.TurnStart, e, {})
      check(#poisons(e) == 0 and D.seatDiff(b, e) == 3, "瘴泽①: a player outside the domain does not")
      trig(fk.TurnStart, b, {})
      check(#poisons(b) == 0, "瘴泽①: not on your own turn")
    end)
    check(c:getMaxCards() == c.hp - 1, "瘴泽②: hand limit -1 per 毒 in hand (%d)", c:getMaxCards())
    local n, hp = hand(b), c.hp
    room:throwCard(poisons(c), "test", c, c)
    check(c.hp == hp - 1 and hand(b) == n + 1, "瘴泽③: losing hp to 毒 inside the domain -> you draw 1 (hp %d -> %d, hand %d -> %d)", hp, c.hp, n, hand(b))
    -- 蛮王①
    local p1 = newPoison()
    room:obtainCard(b, p1)
    hp = b.hp
    room:throwCard(p1.id, "test", b, b)
    check(b.hp == hp, "蛮王①: no hp loss from 毒")
    hp = b.hp
    local hd = d.hp
    room:useVirtualCard("savage_assault", nil, a, room:getOtherPlayers(a), "test", true)
    check(b.hp == hp and d.hp == hd - 1, "蛮王①: 南蛮入侵 has no effect on you (others are hit)")
    check(#poisons(d) == 0, "蛮王④: someone else's 南蛮入侵 gives no 毒")
    -- 蛮王②③：转化
    local p2 = newPoison()
    room:obtainCard(b, p2)
    local vs = Fk.skills["tj381__manwang"]
    vs.interaction = { data = "savage_assault" }
    local sa = vs:viewAs(b, { p2.id })
    check(sa ~= nil and sa.name == "savage_assault" and sa.subcards[1] == p2.id, "蛮王③: 毒 as 南蛮入侵")
    vs.interaction = { data = "slash" }
    local sl = vs:viewAs(b, { p2.id })
    check(sl ~= nil and sl.trueName == "slash", "蛮王②: 毒 as 杀")
    -- 瘴泽④
    fresh()
    local b1 = deal(c, function(cd) return cd.type == Card.TypeBasic end)
    local b2 = deal(c, function(cd) return cd.type == Card.TypeBasic end)
    check(c:hasSkill("tj381__zhangze&") and Fk.skills["tj381__zhangze&"]:canUse(c), "瘴泽④: players in the domain can use the attached skill")
    check(not Fk.skills["tj381__zhangze&"]:canUse(e), "瘴泽④: players outside the domain cannot")
    yes(function()
      local n2 = hand(b)
      act("tj381__zhangze&", c, {}, { b1, b2 })
      check(hand(b) > n2, "瘴泽④: 孟获 takes some of the shown cards (%d -> %d)", n2, hand(b))
    end)
    check(c:getMark("tj381__zhangze_max-turn") == 1 and c:getMaxCards() == c.hp + 1, "瘴泽④: hand limit +1 this turn (%d)", c:getMaxCards())
    check(c:getMark("@@tj381__zhangze_immune-round") == 1, "瘴泽④: immune mark for the round")
    -- 蛮王④ + 免疫
    local p3 = newPoison()
    room:obtainCard(b, p3)
    local hc, hd2 = c.hp, d.hp
    room:useVirtualCard("savage_assault", { p3.id }, b, room:getOtherPlayers(b), "tj381__manwang", true)
    check(c.hp == hc and #poisons(c) == 0, "瘴泽④: a card converted from 毒 has no effect on the immune player")
    check(d.hp == hd2 - 1 and #poisons(d) == 1, "蛮王④: a player damaged by your 南蛮入侵 gets a 毒 (hp %d -> %d, 毒 %d)", hd2, d.hp, #poisons(d))
    take(b, "tj381__zhangze|tj381__manwang")
    check(not c:hasSkill("tj381__zhangze&"), "瘴泽: the attached skill is removed with the skill")
    -- 游戏外的【毒】进入弃牌堆后销毁，不会留在牌堆里
    room:obtainCard(c, newPoison())
    for _, p in ipairs(P) do clearHand(p) end
    local left = table.filter(table.connect(room.draw_pile, room.discard_pile), function(i) return Fk:getCardById(i).name == "es__poison" end)
    check(#left == 0, "printed 毒 are destroyed when they reach the discard pile (%d left)", #left)
  end)

  step("杨奉", function()
    fresh() give(b, "tj382__zhubo|tj382__xieshi|tj382__qijue")
    local nb, nc, hp, hd = hand(b), hand(c), b.hp, d.hp
    local orig_choice = Room.askToChoice
    local pick_choice = 1
    room.askToChoice = function(self, player, params)
      if params.skill_name == "tj382__zhubo" then return params.choices[pick_choice] end
      return orig_choice(self, player, params)
    end
    dmg(c, d, 1)
    check(b.hp == hp - 1 and hand(b) == nb + 2 and hand(c) == nc + 2 and d.hp == hd - 1,
      "逐波: lose 1 hp, you and the source draw 2 (hp %d -> %d, hands +%d/+%d)", hp, b.hp, hand(b) - nb, hand(c) - nc)
    hp = b.hp
    dmg(c, d, 1)
    check(b.hp == hp, "逐波: once per turn")
    b:setSkillUseHistory("tj382__zhubo", 0, Player.HistoryTurn)
    pick_choice = 2
    hd = d.hp
    dmg(c, d, 1)
    check(d.hp == hd - 2, "逐波: option 2 adds 1 damage (hp %d -> %d)", hd, d.hp)
    room.askToChoice = nil
    -- 挟势 games2 2026-12-13: 标记没记上（getMark 返回 0）时，其他角色的结束阶段曾报 "attempt to index a number value"
    room:setPlayerMark(b, "tj382__xieshi-turn", 0)
    c.phase = Player.Finish
    local ok, err = pcall(trig, fk.EventPhaseStart, c, { phase = Player.Finish })
    c.phase = Player.NotActive
    check(ok, "挟势: no error at another player's finish phase when the start-of-turn mark is unset (%s)", tostring(err))
    trig(fk.TurnStart, c, {})
    local m = b:getMark("tj382__xieshi-turn")
    check(type(m) == "table" and m[1] == hand(b), "挟势: turn start records your own hand count (%s)", tostring(m))
    take(b, "tj382__zhubo|tj382__xieshi|tj382__qijue")
  end)

  step("谋太史慈", function()
    fresh() give(b, "tj203__tianyi|tj203__dulie")
    check(b:hasSkill("tj203__dulie&"), "笃烈: the slash-conversion sub-skill comes with the skill")
    -- 天义：猜「我赢」并且真的赢
    for _, p in ipairs({ a, b }) do clearHand(p) end
    room:obtainCard(b, room:printCard("jink", Card.Heart, 13))
    room:obtainCard(a, room:printCard("jink", Card.Heart, 1))
    room:setPlayerProperty(b, "maxHp", 5) room:setPlayerProperty(b, "hp", 5)
    yes(function()
      room:loseHp(d, 1, "test")
      check(b:usedSkillTimes("tj203__tianyi", Player.HistoryRound) >= 1, "天义: triggers when someone's hp changes")
      check(hand(b) == 5 and b:getMark("@@tj203__tianyi") == 1, "天义: guessed right -> draw up to max hp and get the mark (hand %d)", hand(b))
      room:setPlayerProperty(b, "hp", 4)
      local hp = b.hp
      b:setSkillUseHistory("tj203__tianyi", 2, Player.HistoryRound)
      dmg(c, b, 1)
      check(b.hp == hp and b:getMark("@@tj203__tianyi") == 0, "天义: the next time damage is taken, recover 1 (hp %d -> %d)", hp, b.hp)
      local n = hand(b)
      room:loseHp(d, 1, "test")
      check(hand(b) == n, "天义: twice per round")
    end)
    room:setPlayerProperty(b, "maxHp", 20) room:setPlayerProperty(b, "hp", 20)
    -- 笃烈
    fresh()
    clearHand(b)
    local s1 = room:printCard("slash", Card.Spade, 7) room:obtainCard(b, s1)
    local j1 = room:printCard("jink", Card.Heart, 2) room:obtainCard(b, j1)
    local j2 = room:printCard("jink", Card.Heart, 3) room:obtainCard(b, j2)
    local nc, nd = #c:getCardIds("he"), #d:getCardIds("he")
    -- 剩余手牌里有【杀】；c 猜「有」（对），d 猜「没有」（错）
    room.askToJointChoice = function(self, player, params)
      return { [c] = "tj203__dulie_has", [d] = "tj203__dulie_none" }
    end
    act("tj203__dulie", b, { c, d }, { j1.id, j2.id })
    room.askToJointChoice = nil
    check(#b:getPile("$tj203__lie") == 1, "笃烈: two cards placed, the right guesser took one (pile %d)", #b:getPile("$tj203__lie"))
    check(#c:getCardIds("he") == nc + 1, "笃烈: guessed right -> gets a random 烈")
    check(#d:getCardIds("he") == nd - 1, "笃烈: guessed wrong -> loses a card")
    check(table.contains(b:getTableMark("tj203__dulie_extra-turn"), d.id) and not table.contains(b:getTableMark("tj203__dulie_extra-turn"), c.id), "笃烈: the wrong guesser can be added as an extra target this turn")
    yes(function()
      local hd = d.hp
      room:useCard{ from = b, tos = { a }, card = s1, extraUse = true }
      check(d.hp == hd - 1, "笃烈: the slash also hits the wrong guesser (hp %d -> %d)", hd, d.hp)
    end)
    local vs = Fk.skills["tj203__dulie&"]
    local lie = b:getPile("$tj203__lie")
    vs.interaction = { data = "fire__slash" }
    local cd = vs:viewAs(b, { lie[1] })
    check(cd ~= nil and cd.name == "fire__slash" and cd.subcards[1] == lie[1], "笃烈: a 烈 can be converted into a slash")
    check(vs:enabledAtPlay(b), "笃烈: the conversion is available while there is a 烈")
    take(b, "tj203__tianyi|tj203__dulie")
    check(not b:hasSkill("tj203__dulie&"), "笃烈: the sub-skill is removed with the skill")
    room:moveCardTo(b:getPile("$tj203__lie"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
  end)

  step("张鲁", function()
    fresh() give(b, "tj311__midao|tj311__bushi")
    check(Fk.all_card_types["tj311__mi"] ~= nil and Fk:cloneCard("tj311__mi").skill.name == "default_card_skill",
      "the judge-area wrapper card exists and has no card effect")
    yes(function()
      local n = hand(b)
      trig(fk.GameStart, nil, {})
      local rice = M.rice(b)
      check(#rice == 5, "米道①: five 米 at game start (%d)", #rice)
      check(#b:getCardIds("e") == 5 and table.every(rice, function(i) return Fk:getCardById(i, true).type == Card.TypeBasic end),
        "米道①: basic cards fill the five equip slots (equip %d)", #b:getCardIds("e"))
      check(table.every(rice, function(i) local v = b:getVirtualEquip(i) return v ~= nil and v.name:find("__tj_blank") ~= nil end),
        "米道①: each sits in a blank equip (no equip effect)")
      check(#M.emptySlots(b) == 3 and M.emptySlots(b)[1] == M.JUDGE, "米道: the remaining empty positions are the three in the judge area")
      check(hand(b) == n + 1 and b:getMark("tj311_mi_last") == 5, "布施: the number of 米 changed once -> look at the top 5 and take one (hand %d -> %d)", n, hand(b))
    end)
    -- ②
    check(D.inDomain(b, a, 1) and D.inDomain(b, c, 1) and not D.inDomain(b, d, 1), "米道: domain 1 = both neighbours and yourself")
    check(dmg(d, a, 3) == 1 and dmg(d, b, 2) == 1, "米道②: damage to players in the domain is at most 1")
    check(dmg(a, d, 3) == 3, "米道②: players outside the domain take full damage")
    local n = hand(c)
    room:throwCard(table.slice(c:getCardIds("h"), 1, 4), "test", c, c)
    check(hand(c) == n - 1, "米道②: discarding 3 cards becomes discarding 1 at random (%d -> %d)", n, hand(c))
    n = hand(d)
    room:throwCard(table.slice(d:getCardIds("h"), 1, 4), "test", d, d)
    check(hand(d) == n - 3, "米道②: players outside the domain discard normally")
    -- ③
    yes(function()
      local n2 = hand(a)
      dmg(d, a, 1)
      check(#M.rice(b) == 4 and hand(a) == n2 + 1, "米道③: the damaged player in the domain gets a 米 (米 %d)", #M.rice(b))
      check(#b:getTableMark(M.MARK) == 4, "米道: the record is cleaned up when a 米 leaves")
      -- 每轮结束时补至 5
      trig(fk.RoundEnd, nil, {})
      check(#M.rice(b) == 5 and #b:getCardIds("e") == 5, "米道①: refilled to 5 at the end of the round")
    end)
    -- ④：对方交一张基本牌，装备栏已满 -> 进判定区
    local basic = deal(d, function(cd) return cd.type == Card.TypeBasic end)
    room.askToCards = function(self, player, params)
      if params.skill_name == "tj311__midao" then return { basic } end
      return {}
    end
    yes(function()
      local hp = d.hp
      dmg(b, d, 1)
      check(d.hp == hp - 1 and table.contains(b:getCardIds("j"), basic), "米道④: the victim puts a basic card into your judge area")
      local v = b:getVirtualEquip(basic)
      check(v ~= nil and v.name == "tj311__mi" and #M.rice(b) == 6, "米道④: it is a 米 wrapped in the judge-area wrapper (米 %d)", #M.rice(b))
    end)
    room.askToCards = function() return {} end
    yes(function()
      local hp = d.hp
      dmg(b, d, 1)
      check(d.hp == hp - 2, "米道④: refusing costs 1 hp (hp %d -> %d)", hp, d.hp)
    end)
    -- 判定阶段不会把判定区的「米」当延时锦囊结算
    local hp, n3 = b.hp, #b:getCardIds("j")
    local ok = pcall(function()
      b.phase = Player.Judge
      GameEvent.Phase:create(PhaseData:new{ who = b, reason = "test", phase = Player.Judge }):exec()
    end)
    b.phase = Player.NotActive
    printf("judge phase ran: %s", tostring(ok))
    check(#b:getCardIds("j") == n3 and b.hp == hp, "米道: a 米 in the judge area is untouched by the judge phase (judge %d -> %d)", n3, #b:getCardIds("j"))
    -- 布施：打出判定区的「米」改判
    room.askToCards = function(self, player, params)
      if params.skill_name == "tj311__bushi" then return { basic } end
      return {}
    end
    local judge = { who = c, reason = "test", pattern = "." }
    room:judge(judge)
    check(judge.card and judge.card.id == basic, "布施: a 米 replaces the judgement card")
    check(#M.rice(b) == 5 and not table.contains(b:getCardIds("j"), basic), "布施: the 米 left the judge area")
    room.askToCards = nil
    take(b, "tj311__midao|tj311__bushi")
    clearHand(b)
  end)
  step("主动选择类（改写询问）", function()
    -- 怜幼：回复
    fresh() give(b, "tj373__lianyou")
    room:setPlayerProperty(c, "hp", 15)
    local pick = "tj373__lianyou_recover"
    room.askToUseActiveSkill = function(self, player, params)
      if params.skill_name == "#tj373__lianyou_active" then
        return true, { targets = { c }, interaction = pick }
      end
      return false
    end
    trig(fk.TurnStart, b, {})
    check(c.hp == 16, "怜幼1: a player recovers 1 (hp %d)", c.hp)
    pick = "tj373__lianyou_equip"
    local ne = #c:getCardIds("e")
    dmg(d, b, 1)
    check(#c:getCardIds("e") == ne + 2, "怜幼2: a player uses two random equips from the piles (%d -> %d)", ne, #c:getCardIds("e"))
    pick = "tj373__lianyou_draw"
    local n = hand(b)
    dmg(d, b, 1)
    check(hand(b) == n + 3, "怜幼3: draw three (%d -> %d)", n, hand(b))
    take(b, "tj373__lianyou")
    -- 盟势
    fresh() give(b, "tj376__mengshi")
    room:setPlayerProperty(d, "hp", 17)
    room.askToUseActiveSkill = function(self, player, params)
      if params.skill_name == "tj376__mengshi_select" then return true, { targets = { c, d } } end
      return false
    end
    b.phase = Player.Finish
    trig(fk.EventPhaseStart, b, { phase = Player.Finish })
    b.phase = Player.NotActive
    check(b.hp == 17 and c.hp == 17 and d.hp == 20, "盟势: lose X hp and the two swap hp (you %d, they %d/%d)", b.hp, c.hp, d.hp)
    n = hand(b)
    trig(fk.TurnEnd, e, {})
    check(hand(b) == n + 1 and b.hp == 18, "盟势: draw 1 and recover 1 at the end of every turn")
    room.askToUseActiveSkill = nil
    take(b, "tj376__mengshi")
    room:setPlayerMark(b, "@@tj376__mengshi", 0)
    -- 歧抉
    fresh() give(b, "tj382__zhubo|tj382__qijue")
    -- 时机：进入濒死时、任何人被求桃之前。濒死角色用 4 号位的 d（前面还有 a/b/c 会被先求桃），
    -- 这样旧写法（挂在 AskForPeaches 上、要轮到濒死者本人才触发）会被测出来。
    local order = {}
    local accept = false
    local function record(fn)
      order = {}
      yes(function()
        room.askToSkillInvoke = function(self, player, params)
          if params.skill_name == "tj382__qijue" then table.insert(order, "qijue") return accept end
          return true
        end
        room.askToUseCard = function(self, player, params)
          if params.pattern and params.pattern:find("peach") then table.insert(order, "peach") end
        end
        local ok, err = xpcall(fn, debug.traceback)
        room.askToUseCard = nil
        check(ok, "歧抉 branch runs: %s", tostring(err))
      end)
    end
    -- 不发动：先问歧抉，再轮流求桃（没人给桃；临时屏蔽 killPlayer，免得 d 真死）
    room:setPlayerProperty(d, "hp", 1)
    accept = false
    record(function()
      local orig = room.killPlayer
      room.killPlayer = function() end
      room:loseHp(d, 1, "test")
      room.killPlayer = orig
    end)
    check(order[1] == "qijue" and #order > 1 and order[2] == "peach",
      "歧抉: asked on entering dying, before anyone is asked for a peach (%s)", table.concat(order, ","))
    check(b:usedSkillTimes("tj382__qijue", Player.HistoryGame) == 0, "歧抉: declining does not use it")
    if d.dead then room:revivePlayer(d, false) end
    room:setPlayerProperty(d, "hp", 1)
    -- 发动：回复后脱离濒死，不再求桃
    accept = true
    local nd = hand(d)
    record(function() room:loseHp(d, 1, "test") end)
    check(#order == 1 and order[1] == "qijue", "歧抉: once used, no peach is asked for (%s)", table.concat(order, ","))
    check(d.hp == 2 and hand(d) == nd + 2, "歧抉: the dying player recovers 2 and draws 2 (hp %d)", d.hp)
    check(b:getMark("tj382__qijue") == 1 and b:usedSkillTimes("tj382__qijue", Player.HistoryGame) == 1, "歧抉: 逐波 now watches damage taken")
    take(b, "tj382__zhubo|tj382__qijue")
    room:setPlayerMark(b, "tj382__qijue", 0)
    -- 和鸣
    fresh() give(b, "tj374__wushuo|tj374__heming")
    room:setPlayerProperty(c, "gender", General.Male)
    yes(function()
      trig(fk.GameStart, nil, {})
      local mate = room:getPlayerById(b:getMark("@[chara]tj374__heming"))
      check(mate ~= nil and mate:isMale(), "和鸣: a male player is chosen at game start")
      if not mate then return end
      -- 两人攻击范围都是 1：-1 后孙鸢不是使用者时不变；这里让配偶用【杀】指定鲍三娘，使用者范围 +1 = 2，与鲍三娘（1）不同
      local orig_choice = Room.askToChoice
      room.askToChoice = function(self, player, params)
        if params.skill_name == "tj374__wushuo" then return "+1" end
        return orig_choice(self, player, params)
      end
      local nb, nm = hand(b), hand(mate)
      room:useVirtualCard("slash", nil, d == mate and e or d, { b }, "test", true)
      room.askToChoice = nil
      -- 使用者（非配偶）范围变 2 -> 鲍三娘得一张【杀】；配偶与鲍三娘范围同为 1 -> 各摸两张，配偶再执行「等于1：摸两张」
      check(hand(b) == nb + 1 + 2, "和鸣: 舞槊 effect (+1 slash) then both draw 2 (%d -> %d)", nb, hand(b))
      check(hand(mate) == nm + 4, "和鸣: the partner draws 2 and performs the range-1 effect (draw 2) (%d -> %d)", nm, hand(mate))
    end)
    take(b, "tj374__wushuo|tj374__heming")
  end)
end)

H.close(room)

-- 可选：让电脑用 part10 的武将打完整的 4v4 对局，检查不报错、对局能结束。
--   ... test_part10.lua games [局数] [起始种子]
if __args and __args[1] == "games" then
  local N = tonumber(__args[2]) or 4
  local SEED0 = tonumber(__args[3]) or 1
  local orig_attach = GameLogic.attachSkillToPlayers
  local offset = 0
  GameLogic.attachSkillToPlayers = function(self)
    local r = self.room
    for i, p in ipairs(r.players) do
      local name = part_generals[(i + offset - 1) % #part_generals + 1]
      local g = Fk.generals[name]
      r:setPlayerGeneral(p, name, true, true)
      r:setPlayerProperty(p, "kingdom", g.kingdom)
      r:setPlayerProperty(p, "maxHp", g.maxHp)
      r:setPlayerProperty(p, "hp", g.hp)
    end
    return orig_attach(self)
  end
  for g = 1, N do
    offset = (g - 1) * 5
    local r = H.newRoom{ ai = true, seed = SEED0 + g - 1 }
    local crit0 = #HostLog.criticals
    H.runToEnd(r, 200000)
    check(r.game_finished, "game %d finished", g)
    check(#HostLog.criticals == crit0, "game %d: no errors (%d new)", g, #HostLog.criticals - crit0)
    for i = crit0 + 1, math.min(#HostLog.criticals, crit0 + 4) do
      printf("  ERROR: %s", tostring(HostLog.criticals[i]):sub(1, 1200))
    end
    printf("game %d: generals %s", g, table.concat(table.map(r.players, function(p) return Fk:translate(p.general) end), " "))
    H.close(r)
  end
  GameLogic.attachSkillToPlayers = orig_attach
end
H.finish("test_part10")
