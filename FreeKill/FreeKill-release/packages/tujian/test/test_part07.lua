-- part07 的测试
--   SGS4V4_TEST_EXTRA=tujian timeout 300 python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part07.lua 2>&1 | head -c 6000
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local S = require "packages.tujian.pkg.summon_util"

-- init.lua 里的 TUJIAN_EXTRA_PART 在测试环境不起作用（沙箱里没有 getenv），part07 没被加载时手动装成一个临时包。
if not Fk.generals["tj192__lezhouyu"] then
  local ext = Package:new("tujian_part07")
  ext.extensionName = "tujian"
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part07/skills")
    require("packages.tujian.pkg.part07.generals")(ext)
    Fk:loadPackage(ext)
  end, debug.traceback)
  check(ok, "part07 loads: %s", tostring(err))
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
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part07/generals.lua")(fake) end)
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
printf("part07: %d generals, %d skills registered", #part_generals, count_s)
check(#part_generals == 35, "all 35 generals are listed (陈寿 retired) (%d)", #part_generals)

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

  -- STEPS BEGIN
  local e, f = P[5], P[6]
  local SHOWN = "@@tj_shown-inhand"
  local function hand(p) return p:getHandcardNum() end
  local function trig(ev, target, data) return room.logic:trigger(ev, target, data or {}) end
  local function take(p, skills) room:handleAddLoseSkills(p, "-" .. skills:gsub("|", "|-"), nil, false, true) end
  local function fresh()
    for _, p in ipairs(P) do
      strip(p)
      clearHand(p)
      for name, _ in pairs(table.simpleClone(p.mark)) do room:setPlayerMark(p, name, 0) end
      for _, pile in pairs(table.simpleClone(p.special_cards or {})) do
        if #pile > 0 then room:moveCardTo(table.simpleClone(pile), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test") end
      end
      if not p.faceup then p:turnOver() end
      if p.chained then p:setChainState(false) end
      p:drawCards(4, "test")
      p.drank = 0
      room:broadcastProperty(p, "drank")
      p.phase = Player.NotActive
    end
    reset()
    -- 摸牌堆快见底时先洗牌：deal() 只在摸牌堆里找牌
    if #room.draw_pile < 60 then room:shuffleDrawPile() end
  end
  --- 在房间协程里直接执行一个主动技的效果
  local function act(skill, from, tos, cards)
    Fk.skills[skill]:onUse(room, { from = from, tos = tos or {}, cards = cards or {} })
  end
  --- 临时改写若干询问函数：overrides = { 方法名 = { 技能名或 nil, function(player, params) ... end } }，
  --- 只拦截指定技能的询问，其余走引擎原函数（引擎自己也用 askToChoice 给同时机的技能排序）
  local function with(overrides, body, all_yes)
    for m, o in pairs(overrides) do
      room[m] = function(self, player, params)
        if o[1] == nil or params.skill_name == o[1] then
          local r, r2 = o[2](player, params)
          if r ~= nil then return r, r2 end
        end
        return Room[m](self, player, params)
      end
    end
    if all_yes then room.askToSkillInvoke = function() return true end end
    local ok, err = xpcall(body, debug.traceback)
    for m in pairs(overrides) do room[m] = nil end
    room.askToSkillInvoke = nil
    check(ok, "scripted branch runs without error: %s", tostring(err))
  end
  local function first(n)
    return function(player, params)
      local t = {}
      for i = 1, n or math.max(params.min_num or 1, 1) do t[i] = params.targets[i] end
      return t
    end
  end
  local function pickPlayer(p) return function() return { p } end end
  local function phase(p, ph)
    p.phase = ph
    trig(fk.EventPhaseStart, p, { phase = ph })
    p.phase = Player.NotActive
  end
  local function setHand(p, preds)
    room:throwCard(p:getCardIds("h"), "test", p, p)
    for _, pred in ipairs(preds) do deal(p, pred) end
  end
  local function named(n) return function(c) return c.trueName == n end end
  local function colored(col) return function(c) return c.color == col end end
  local function suited(s) return function(c) return c.suit == s and c.type ~= Card.TypeEquip end end
  local function marked(p, mark)
    return #table.filter(p:getCardIds("h"), function(id) return Fk:getCardById(id):getMark(mark) ~= 0 end)
  end

  step("界周泰", function()
    fresh() give(b, "tj204__buqu")
    room:setPlayerProperty(b, "hp", 1)
    dmg(a, b, 1)
    check(b.hp == 1 and #b:getPile("tj204__buqu_scar") == 1, "不屈: first scar brings hp back to 1 (hp %d, scars %d)", b.hp, #b:getPile("tj204__buqu_scar"))
    check(b:getMaxCards() == 1, "不屈: hand limit equals the number of scars (%d)", b:getMaxCards())
    -- 第二次：让牌堆顶是同点数的牌 -> 进弃牌堆、重铸四种花色 -> 上次伤害来源失去 1 点体力
    local num = Fk:getCardById(b:getPile("tj204__buqu_scar")[1]).number
    setHand(b, { suited(Card.Spade), suited(Card.Heart), suited(Card.Club), suited(Card.Diamond) })
    local same = table.find(room.draw_pile, function(id) return Fk:getCardById(id).number == num end)
    if check(same ~= nil, "不屈: found a card with the same number in the draw pile") then
      table.removeOne(room.draw_pile, same)
      table.insert(room.draw_pile, 1, same)
      local ahp = a.hp
      with({ askToCards = { "tj204__buqu", function(player, params)
        room:setPlayerProperty(b, "hp", 1) -- 测试里没人救，手动拉回 1 点免得真的阵亡
        return table.simpleClone(b:getCardIds("h"))
      end } }, function()
        room:setPlayerProperty(b, "hp", 1)
        dmg(a, b, 1)
      end)
      check(#b:getPile("tj204__buqu_scar") == 1, "不屈: a scar with a repeated number is not kept (%d)", #b:getPile("tj204__buqu_scar"))
      check(hand(b) == 4, "不屈: the four chosen cards were recast (%d in hand)", hand(b))
      check(a.hp == ahp - 1, "不屈: recasting four suits makes the last damage source lose 1 hp (%d -> %d)", ahp, a.hp)
    end
    check(not b.dead, "不屈: 周泰 is still alive")

    fresh() give(c, "tj204__fenji")
    local n, hp = hand(b), c.hp
    with({}, function() room:throwCard(b:getCardIds("h")[1], "test", b, a) end, true)
    check(c.hp == hp - 1 and hand(b) == n - 1 + 2, "奋激: lose 1 hp, the player whose card was discarded draws two (hp %d, hand %d)", c.hp, hand(b))
    hp = c.hp
    with({}, function() room:throwCard(b:getCardIds("h")[1], "test", b, b) end, true)
    check(c.hp == hp, "奋激: discarding one's own card does not trigger")
  end)

  step("界关兴&张苞", function()
    fresh() give(a, "tj126__tongxin")
    local eq = table.find(room.draw_pile, function(id) return Fk:getCardById(id).type == Card.TypeEquip end)
    room:moveCardIntoEquip(b, eq, "test", true, b)
    local suit = Fk:getCardById(eq).suit
    setHand(a, { suited(suit) })
    act("tj126__tongxin", a, {}, { a:getCardIds("h")[1] })
    check(table.contains(a:getCardIds("h"), eq), "同心: takes the equipment of the shown suit from the field")
    check(Fk.skills["tj126__fuhun"] ~= nil and Fk.skills["tj126__paoxiao"] ~= nil and Fk.skills["tj126__wusheng"] ~= nil, "父魂/咆哮/武圣 are loaded")
  end)

  step("张嶷", function()
    fresh() give(b, "tj137__shizhi")
    with({}, function() trig(fk.TurnEnd, a, {}) end, true)
    check(not b.faceup and hand(b) == 7 and marked(b, SHOWN) == 3, "矢志: turn over, draw three shown cards (faceup %s, hand %d, shown %d)", tostring(b.faceup), hand(b), marked(b, SHOWN))
    local n = hand(b)
    with({}, function() trig(fk.TurnEnd, a, {}) end, true)
    check(hand(b) == n, "矢志: an odd number of shown cards does not trigger")

    fresh() give(a, "tj137__wurong")
    setHand(a, { named("jink"), named("jink") })
    setHand(b, { named("slash"), named("slash") })
    local hp = b.hp
    with({ askToChoice = { "tj137__wurong", function() return "tj137__wurong_hidden" end } }, function()
      act("tj137__wurong", a, { b })
    end)
    check(b.hp == hp - 2, "怃戎: two 闪 (rock) beat two 杀 (scissors): 2 damage (%d -> %d)", hp, b.hp)
    check(marked(b, SHOWN) == 0, "怃戎: the shown cards are hidden again afterwards")
    setHand(a, { named("slash"), named("slash") })
    setHand(b, { named("jink"), named("jink") })
    hp = b.hp
    with({ askToChoice = { "tj137__wurong", function() return "tj137__wurong_any" end } }, function()
      act("tj137__wurong", a, { b })
    end)
    check(b.hp == hp, "怃戎: 杀 loses to 闪, no damage")
  end)

  step("谋孙休", function()
    fresh() give(a, "tj225__zhumie")
    local n = hand(b)
    with({ askToChoosePlayers = { "tj225__zhumie", pickPlayer(b) },
           askToChoice = { "tj225__zhumie", function(player, params) return params.choices[1] end } }, function()
      phase(a, Player.Start)
    end)
    check(hand(b) == n - 1 and b:getMark("@tj225__zhumie_zhu") == 1, "诛灭: discards X=1 card and gains a 诛 mark (hand %d, mark %d)", hand(b), b:getMark("@tj225__zhumie_zhu"))
    local lost = dmg(c, b, 1)
    check(lost == 2 and b:getMark("@tj225__zhumie_zhu") == 0, "诛灭: a marked player takes +1 damage and loses the mark (%d)", lost)
    local eq = table.find(room.draw_pile, function(id) return Fk:getCardById(id).type == Card.TypeEquip end)
    room:moveCardIntoEquip(b, eq, "test", true, b)
    with({ askToChoosePlayers = { "tj225__zhumie", pickPlayer(b) },
           askToChoice = { "tj225__zhumie", function(player, params) return params.choices[#params.choices] end } }, function()
      dmg(c, a, 1)
    end)
    check(table.contains(a:getCardIds("h"), eq) and a:getMark("tj225__zhumie_add") == 1, "诛灭: option 2 hands over the equipment and X grows by 1")

    fresh() give(a, "tj225__tuizhan")
    n = hand(b)
    act("tj225__tuizhan", a, { b })
    check(hand(b) == n + 1, "推盏: the chosen target takes a card from 五谷丰登 (%d -> %d)", n, hand(b))
    check(Fk.skills["tj225__zhaofu"]:hasTag(Skill.Lord), "诏缚 is a lord skill")
  end)

  step("谋卑弥呼", function()
    fresh() give(a, "tj316__guishu")
    room:setPlayerProperty(a, "kingdom", "qun")
    for _, p in ipairs(P) do if p ~= a then room:setPlayerProperty(p, "kingdom", "wei") end end
    setHand(a, { colored(Card.Black), colored(Card.Black) })
    local g0 = hand(a)
    local hp = c.hp
    with({ askToCards = { "tj316__guishu", function() return { a:getCardIds("h")[1] } end },
           askToChoice = { "tj316__guishu", function() return "qun" end } }, function()
      dmg(b, c, 1)
    end)
    check(c.hp == hp - 1, "鬼术: the damage still happens")
    check(hand(a) == g0 - 1 + 1 + 3, "鬼术: recast a black card, become the source, draw three (%d)", hand(a))
    local n = hand(a)
    with({ askToCards = { "tj316__guishu", function() return { a:getCardIds("h")[1] } end } }, function() dmg(b, c, 1) end)
    check(hand(a) == n, "鬼术: non-card damage only once per turn")
    -- 红色：改伤害目标
    for name, _ in pairs(table.simpleClone(a.mark)) do room:setPlayerMark(a, name, 0) end
    setHand(a, { colored(Card.Red) })
    hp = c.hp
    local ahp = a.hp
    with({ askToCards = { "tj316__guishu", function() return { a:getCardIds("h")[1] } end },
           askToChoice = { "tj316__guishu", function() return "qun" end } }, function()
      dmg(b, c, 1)
    end)
    check(c.hp == hp and a.hp == ahp - 1, "鬼术: a red card redirects the damage to the chosen kingdom (c %d, a %d)", c.hp, a.hp)

    fresh() give(a, "tj316__tianzhao")
    setHand(a, { colored(Card.Red), colored(Card.Black) })
    setHand(b, { colored(Card.Red), colored(Card.Red), colored(Card.Black) })
    with({ askToChoice = { "tj316__tianzhao", function(player, params)
             if player == a then return "tj316__tianzhao_red" end
             return params.choices[1]
           end },
           askToChoosePlayers = { "tj316__tianzhao", pickPlayer(b) } }, function()
      room:loseHp(a, 1, "test")
    end)
    check(hand(b) == 1 and hand(a) == 3, "天照（阳）: discard own red cards, receive all red cards of the target (a %d, b %d)", hand(a), hand(b))
    check(a:getSwitchSkillState("tj316__tianzhao") == fk.SwitchYin, "天照: switches to yin")
    local hp = b.hp
    room:loseHp(a, 1, "test")
    check(a:getSwitchSkillState("tj316__tianzhao") == fk.SwitchYin and b.hp == hp, "天照（阴）: nothing happens when the conversion is declined")
  end)

  step("界邓艾", function()
    local X = require "packages.tujian.pkg.part07.xumou_util"
    fresh() give(b, "tj017__tuntian")
    room.current = a
    local d0 = b:distanceTo(d)
    with({}, function() room:throwCard(b:getCardIds("h")[1], "test", b, b) end, true)
    local fields = #b:getPile("tj017__tuntian_field")
    check(fields + hand(b) - 3 == 1, "屯田: the judge card becomes a 田 or (♥) goes to hand (田 %d, hand %d)", fields, hand(b))
    check(b:distanceTo(d) == math.max(1, d0 - fields), "屯田: distance -X (%d -> %d with %d 田)", d0, b:distanceTo(d), fields)

    fresh() give(b, "tj017__jixi|tj017__qianyao")
    room.current = a
    with({ askToCards = { "tj017__jixi", function() return { b:getCardIds("h")[1] } end } }, function()
      b:drawCards(1, "test")
    end)
    check(#X.cards(b) >= 1, "急袭: premeditates a hand card after obtaining cards (%d 蓄谋 cards)", #X.cards(b))
    local k = #X.cards(b)
    local eq = table.find(room.draw_pile, function(id) return Fk:getCardById(id).type == Card.TypeEquip end)
    room:moveCardIntoEquip(c, eq, "test", true, c)
    check(#X.cards(b) == k and b:getMark("tj017__jixi_3-round") == 0, "急袭③: declining keeps the 蓄谋 card and the round use")
    local n = hand(b)
    dmg(b, c, 1)
    check(hand(b) == n, "潜曜: nothing after the first damage")
    dmg(c, b, 1)
    check(hand(b) == n + math.max(1, math.min(3, #X.cards(b))), "潜曜: draws after the second damage dealt or taken (%d -> %d)", n, hand(b))
    room:moveCardTo(b:getCardIds("j"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
  end)

  step("界吕布", function()
    fresh() give(b, "tj270__kuangzhan|tj270__douhun|tj270__liyu|tj270__wushuang")
    local eq = table.find(room.draw_pile, function(id) return Fk:getCardById(id).type == Card.TypeEquip end)
    room:moveCardIntoEquip(a, eq, "test", true, a)
    local na, nb = hand(a), hand(b)
    local ne = #a:getCardIds("e")
    dmg(a, b, 2)
    check(na + ne - hand(a) - #a:getCardIds("e") == 2 and #a:getCardIds("e") == math.max(0, ne - 2),
      "狂战: the source discards one card per damage point, equipment first (equip %d -> %d, hand %d -> %d)", ne, #a:getCardIds("e"), na, hand(a))
    check(hand(b) == nb + 2, "狂战: draws one per damage point (%d -> %d)", nb, hand(b))
    nb = hand(b)
    with({}, function() phase(b, Player.Draw) end, true)
    check(hand(b) == nb + 1 and Fk:getCardById(b:getCardIds("h")[#b:getCardIds("h")]).trueName == "slash", "斗魂②: gets a 杀 from the draw pile")
    nb = hand(b)
    local nc = hand(c)
    with({ askToChooseCards = { "tj270__liyu", function() return { c:getCardIds("h")[1] } end } }, function()
      dmg(b, c, 1, nil, Fk:cloneCard("slash"))
    end)
    check(hand(b) == nb + 1 and hand(c) == nc, "利驭: takes a card, the victim draws the same number (b %d, c %d)", hand(b), hand(c))
  end)

  step("魔貂蝉", function()
    fresh() give(a, "tj272__huanhuo|tj272__biyue")
    with({ askToChoosePlayers = { "tj272__huanhuo", function() return { b, c } end } }, function() trig(fk.RoundStart, nil, {}) end)
    check(b:getMark("@tj272__huanhuo") == 2 and c:getMark("@tj272__huanhuo") == 2, "幻惑: the two chosen players are marked")
    local n = hand(a)
    phase(b, Player.Finish)
    check(hand(a) == n + 1, "闭月: draws in the finish phase of a 幻惑 player (%d -> %d)", n, hand(a))
    n = hand(a)
    phase(d, Player.Finish)
    check(hand(a) == n, "闭月: not in other players' finish phases")
    phase(a, Player.Finish)
    check(hand(a) == n + 1, "闭月: draws in her own finish phase")
  end)

  step("乐诸葛果", function()
    local R = require "packages.tujian.pkg.part07.rhyme_util"
    check(R.same(Fk:cloneCard("slash"), Fk:cloneCard("archery_attack")), "押韵: 杀 / 万箭齐发")
    check(not R.same(Fk:cloneCard("slash"), Fk:cloneCard("peach")), "押韵: 杀 / 桃 do not rhyme")
    check(R.same(Fk:cloneCard("jink"), Fk:cloneCard("lightning")), "押韵: 闪 / 闪电")
    fresh() give(b, "tj155__xidi")
    trig(fk.GameStart, nil, {})
    check(marked(b, "@@tj155__xidi-inhand") == 4, "羲笛: the starting hand is marked 笛 (%d)", marked(b, "@@tj155__xidi-inhand"))
    room.current = a
    room:throwCard(b:getCardIds("h")[1], "test", b, b)
    check(hand(b) == 4 and marked(b, "@@tj155__xidi-inhand") == 4, "羲笛: losing a 笛 out of turn gets a new 笛 from the pile top (hand %d, 笛 %d)", hand(b), marked(b, "@@tj155__xidi-inhand"))
  end)

  step("关樾", function()
    fresh() give(a, "tj176__fenhui|tj176__shouzhi") give(b, "tj176__xingmen")
    b:drawCards(3, "test")
    local reds = #table.filter(table.slice(b:getCardIds("h"), 5, 8), function(id) return Fk:getCardById(id).color == Card.Red end)
    check(marked(b, "@@tj176__xingmen-inhand") == reds, "兴门: red cards drawn together are marked (%d of %d)", marked(b, "@@tj176__xingmen-inhand"), reds)
    room:setPlayerMark(a, "tj176__fenhui_count", { [tostring(c.id)] = 3 })
    local n = hand(a)
    act("tj176__fenhui", a, { c })
    check(c:getMark("@tj176__fenhui_hatred") == 3 and hand(a) == n + 3, "奋恚: X 恨 marks, draw X")
    local lost = dmg(b, c, 1)
    check(lost == 2 and c:getMark("@tj176__fenhui_hatred") == 2, "奋恚: +1 damage per 恨 removed (%d)", lost)
  end)

  -- 陈寿已撤下（线下武将，线上先不收录）

  step("谋孙休·诏缚（主公位）", function()
    fresh()
    local L = table.find(room.players, function(p) return p.role == "lord" end)
    if check(L ~= nil, "a lord exists") then
      give(L, "tj225__zhaofu")
      check(L:hasSkill("tj225__zhaofu"), "诏缚: the lord skill is active on the lord seat (role_shown %s)", tostring(L.role_shown))
      local w = table.find(room.alive_players, function(p) return p ~= L end)
      room:setPlayerProperty(w, "kingdom", "wu")
      local sid = deal(w, function(cd) return cd.name == "slash" end)
      w:filterHandcards()
      check(sid and Fk:getCardById(sid).name == "stab__slash", "诏缚: a wu character's 杀 counts as 刺杀 (%s)", sid and Fk:getCardById(sid).name)
      local n = hand(w)
      with({}, function() phase(w, Player.Finish) end, true)
      check(hand(w) >= n, "诏缚: the lord may let a wu character draw in the finish phase (%d -> %d)", n, hand(w))
      -- 引擎只在开局发初始技能时卡主公技：身份是主公、身份已亮明、模式属于身份模式（role_mode）
      check(L.role_shown == true and room:isGameMode("role_mode") and L:canAttachSkill("tj225__zhaofu"),
        "诏缚: the lord seat may receive lord skills at setup (role_shown %s, role_mode %s)", tostring(L.role_shown), tostring(room:isGameMode("role_mode")))
      local o = table.find(room.alive_players, function(p) return p ~= L end)
      check(not o:canAttachSkill("tj225__zhaofu"), "诏缚: a non-lord does not receive it at setup")
      strip(L)
      room:setPlayerProperty(w, "kingdom", "wei")
    end
  end)

  step("界典韦 界李儒 张绣 董白", function()
    fresh() give(b, "tj013__elai")
    room:setPlayerProperty(b, "hp", 18)
    local n = hand(c)
    with({ askToChoosePlayers = { "tj013__elai", pickPlayer(c) } }, function() dmg(a, b, 1) end)
    check(hand(c) == n + 3, "恶来: the chosen player draws X = lost hp cards (%d)", hand(c) - n)

    fresh() give(b, "tj013__tiewei")
    with({ askToChoosePlayers = { "tj013__tiewei", pickPlayer(c) } }, function() trig(fk.RoundStart, nil, {}) end)
    local hb, hc = b.hp, c.hp
    with({ askToChoice = { "tj013__tiewei", function(player, params) return params.choices[1] end } }, function() dmg(a, c, 2) end)
    check(c.hp == hc and b.hp == hb - 2, "铁卫: seals an equip slot and takes the damage instead (b %d, c %d)", b.hp, c.hp)
    check(#b.sealedSlots == 1, "铁卫: one slot is sealed (%d)", #b.sealedSlots)
    room:resumePlayerArea(b, table.simpleClone(b.sealedSlots))

    fresh() give(b, "tj301__juece")
    setHand(c, {})
    local hp = c.hp
    with({ askToChoice = { "tj301__juece", function() return "tj301__juece_damage" end },
           askToChoosePlayers = { "tj301__juece", pickPlayer(c) } }, function() phase(b, Player.Finish) end)
    check(c.hp == hp - 1, "绝策: 1 damage to a player with no more hand cards than you")

    fresh() give(b, "tj293__zhanfan")
    hp = a.hp
    dmg(a, b, 1)
    check(a.hp == hp - 1, "战反: a source without armor loses 1 hp (%d -> %d)", hp, a.hp)

    fresh() give(b, "tj312__xiahui")
    setHand(b, { colored(Card.Black) })
    local id = b:getCardIds("h")[1]
    room:obtainCard(c, id, false, fk.ReasonPrey, c, "test")
    check(Fk:getCardById(id):getMark(SHOWN) ~= 0, "黠慧: a black card taken from her is shown in the taker's hand")
    check(c:prohibitUse(Fk:getCardById(id)), "黠慧: other players cannot use shown cards")
  end)

  -- games 2026-12-13: an "ok" reply with no target used to crash obtainCard (movecard.lua assert)
  step("威刘备·烈骧 give branch", function()
    fresh() give(a, "tj095__liexiang")
    local sk = Fk.skills["tj095__liexiang"]
    sk.interaction = sk.interaction or {}
    sk.interaction.data = 1
    local hp = b.hp
    local reply = { {}, {}, true }
    room.askToChooseCardsAndPlayers = function() return table.unpack(reply) end
    with({ askToChoosePlayers = { "tj095__liexiang", function() return { b } end } }, function()
      act("tj095__liexiang", a)
    end)
    check(b.hp == hp - 1, "烈骧: 1 damage to the chosen player (%d -> %d)", hp, b.hp)
    local nc = hand(c)
    reply = { { c }, { a:getCardIds("h")[1] }, true }
    with({ askToChoosePlayers = { "tj095__liexiang", function() return { b } end } }, function()
      act("tj095__liexiang", a)
    end)
    room.askToChooseCardsAndPlayers = nil
    check(hand(c) == nc + 1, "烈骧: more cards than the target -> may give cards (c %d -> %d)", nc, hand(c))
  end)
  -- STEPS END
end)

H.close(room)

-- 可选：让电脑用 part07 的武将打完整的 4v4 对局，检查不报错、对局能结束。
--   ... test_part07.lua games [局数] [起始种子]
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
H.finish("test_part07")
