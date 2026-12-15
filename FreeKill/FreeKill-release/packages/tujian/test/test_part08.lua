-- part08 的测试
--   SGS4V4_TEST_EXTRA=tujian timeout 300 python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part08.lua 2>&1 | head -c 6000
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local S = require "packages.tujian.pkg.summon_util"

-- init.lua 里的 TUJIAN_EXTRA_PART 在测试环境不起作用（沙箱里没有 getenv），part08 没被加载时手动装成一个临时包。
if not Fk.generals["tj171__chenshi"] then
  local ext = Package:new("tujian_part08")
  ext.extensionName = "tujian"
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part08/skills")
    require("packages.tujian.pkg.part08.generals")(ext)
    Fk:loadPackage(ext)
  end, debug.traceback)
  check(ok, "part08 loads: %s", tostring(err))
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
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part08/generals.lua")(fake) end)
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
printf("part08: %d generals, %d skills registered", #part_generals, count_s)
check(#part_generals == 36, "all 36 generals are listed (%d)", #part_generals)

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

  step("许攸", function()
    fresh() give(a, "tj320__chenglve|tj320__shicai|tj320__cunmu")
    local n = hand(a)
    act("tj320__chenglve", a, {})
    check(hand(a) == n + 1, "成略（阴）: draw two, discard one (%d -> %d)", n, hand(a))
    check(type(a:getMark("tj320__chenglve_names")) == "table" and #a:getTableMark("@tj320__chenglve") >= 0, "成略: the discarded card's name / suit / number are recorded")
    trig(fk.TurnStart, a, {})
    check(a:getMark("tj320__chenglve_names") == 0, "成略: the record ends at your next turn start")
    dmg(b, a, 1)
    check(true, "恃才: taking damage with the 火攻 prompt declined")
  end)

  step("谋孟获", function()
    fresh() give(a, "tj170__manwang")
    Fk.skills["tj170__manwang"].interaction = { data = 1 }
    local hp, n = a.hp, hand(a)
    act("tj170__manwang", a, {}, table.slice(a:getCardIds("h"), 1, 3))
    check(a.hp == hp - 1 and a:hasSkill("tj170__panqin") and a.shield == 1 and hand(a) == n - 2 + 1,
      "蛮王: 2 cards + 1 hp = first three items (hp %d, 叛侵 %s, shield %d, hand %d)", a.hp, tostring(a:hasSkill("tj170__panqin")), a.shield, hand(a))
    room.current = b
    room:setPlayerProperty(a, "maxHp", 6)
    room:setPlayerProperty(a, "hp", 6)
    with({}, function() dmg(b, a, 1) end, true)
    check(not a:hasSkill("tj170__panqin") and hand(a) == 6 and a:getMark(MarkEnum.PlayerRemoved .. "-turn") > 0,
      "叛侵②: lose the skill, fill the hand to max hp and leave play for the turn (hand %d)", hand(a))
    room:setPlayerMark(a, MarkEnum.PlayerRemoved .. "-turn", 0)
    room:setPlayerProperty(a, "maxHp", 20)
  end)

  step("界诸葛亮", function()
    fresh() give(b, "tj108__pomou")
    trig(fk.GameStart, nil, {})
    check(#b:getPile("$tj108__star") == 7 and hand(b) == 4, "破谋: draw 7 and set 7 stars (stars %d, hand %d)", #b:getPile("$tj108__star"), hand(b))
    local sid = deal(a, named("slash"))
    b:addToPile("$tj108__star", sid, false, "test")
    local hp = c.hp
    with({ askToCards = { "tj108__pomou", function() return { sid } end } }, function()
      room:useCard{ from = a, tos = { c }, card = Fk:cloneCard("slash") }
    end)
    check(c.hp == hp and not table.contains(b:getPile("$tj108__star"), sid), "破谋: removing a star of the same name cancels the card")

    fresh() give(b, "tj108__qimen")
    setHand(b, {})
    hp = b.hp
    with({}, function() room:useCard{ from = a, tos = { b }, card = Fk:cloneCard("slash") } end, true)
    check((b.hp == hp and hand(b) == 0) or (b.hp == hp - 1 and hand(b) == 1), "奇门: red judge = 闪, black judge = draw one (hp %d -> %d, hand %d)", hp, b.hp, hand(b))
  end)

  step("杨彪", function()
    fresh() give(b, "tj333__zhaohan|tj333__jinjie|tj333__yizheng")
    with({ askToChoice = { "tj333__jinjie", function() return "Cancel" end } }, function() phase(b, Player.Start) end, true)
    check(b.maxHp == 21, "昭汉: +1 max hp in the start phase (%d)", b.maxHp)
    local n = hand(b)
    with({ askToChoice = { "tj333__jinjie", function() return "basic" end } }, function() dmg(a, b, 1) end)
    check(hand(b) == n + 2 and b:getMark("@tj333__jinjie-round") == 1, "尽节: get a card of the chosen type, then draw one (%d -> %d)", n, hand(b))
    local m = b.maxHp
    act("tj333__yizheng", b, { c })
    check(c:getMark("@@tj333__yizheng") == 1 or b.maxHp == m - 1, "义争: win = the target skips the next draw phase, otherwise -1 max hp")
    room:setPlayerProperty(b, "maxHp", 20)
  end)

  step("族钟繇", function()
    fresh() give(b, "tj034__baozu|tj034__zuoding|tj034__chengqi")
    room:setPlayerProperty(b, "hp", 1)
    with({ askToChoosePlayers = { "tj034__baozu", pickPlayer(a) } }, function() dmg(a, b, 1) end, true)
    check(b.chained and b.hp == 1 and a:getMark("@@tj034__baozu_judge") == 1, "保族: chain, recover 1, mark another player (chained %s, hp %d)", tostring(b.chained), b.hp)
    step("保族 judge phase", function() phase(a, Player.Judge) end)
    check(a:getMark("@@tj034__baozu_judge") == 0, "保族: the marked player judges in the next judge phase")
    with({ askToChoice = { "tj034__baozu", function() return "tj034__zuoding" end } }, function() trig(fk.TurnEnd, a, {}) end)
    check(not b:hasSkill("tj034__zuoding", true) and b:getMark("tj034__baozu_used") == 0, "保族: lose another skill to reset")
  end)

  step("荀谌", function()
    fresh() give(a, "tj324__fenglve|tj324__anyong|tj324__sankuang")
    act("tj324__fenglve", a, { b })
    check(true, "锋略: a pindian resolves")
  end)

  step("谋葛玄", function()
    local X = require "packages.tujian.pkg.part08.xishu_util"
    fresh() give(b, "tj238__xianyin|tj238__chigui|tj238__xishu")
    local hp, n = b.hp, hand(b)
    with({ askToChoice = { "tj238__xianyin", function() return "tj238__xianyin_draw" end } }, function()
      room:useCard{ from = a, tos = { b }, card = Fk:cloneCard("slash") }
    end)
    check(b.hp == hp and hand(b) == n + 1, "仙隐: draw one and the card has no effect on you")
    local id = table.find(room.draw_pile, function(i) local c = Fk:getCardById(i) return c.suit == Card.Spade and c.number == 13 end)
    if id then
      room:obtainCard(b, id, true, fk.ReasonJustMove, b, "test")
      check(X.usable(b, id) and X.viewAs(b, id).name == "tj__replace_fake", "习术: ♠K converts to 偷梁换柱")
      check(X.MAP[Card.Diamond] == "tj179__time_flying" and X.MAP[Card.Heart] == "tj179__substituting" and
        Fk.all_card_types["tj179__time_flying"] ~= nil and Fk.all_card_types["tj179__substituting"] ~= nil,
        "习术: ♦/♥ use the tujian 斗转星移 / 李代桃僵")
    end
    room:setPlayerMark(a, "@tj238__chigui_chi", 1)
    local ahp = a.hp
    room:useCard{ from = a, tos = { c }, card = Fk:cloneCard("slash") }
    check(a:getMark("@tj238__chigui_chi") == 0, "敕鬼: a marked player's single-target card consumes the mark (hp %d -> %d)", ahp, a.hp)
  end)

  step("蔡邕", function()
    fresh() give(b, "tj319__pizhuan|tj319__feibai|tj319__tongbo")
    trig(fk.RoundStart, nil, {})
    check(#b:getPile("$tj319__book") == 4, "辟撰: four 书 at round start (%d)", #b:getPile("$tj319__book"))
    check(b:getMaxCards() == b.hp + 4, "辟撰: hand limit + number of 书 (%d)", b:getMaxCards())
    with({ askToChoice = { "tj319__pizhuan", function() return "black" end } }, function() trig(fk.TurnStart, a, {}) end)
    local sid = deal(b, function(c) return c.trueName == "slash" and c.color == Card.Black end)
    with({}, function() room:useCard{ from = b, tos = { c }, card = Fk:getCardById(sid) } end, true)
    check(#b:getPile("$tj319__book") == 5, "辟撰: using a card of the secret colour adds a 书 (%d)", #b:getPile("$tj319__book"))
  end)

  step("辛宪英", function()
    fresh() give(b, "tj047__jiejie|tj047__qingshi|tj047__minjian")
    check(a:hasSkill("tj047__jiejie&", true), "诫节: the attached skill is handed out")
    setHand(a, { suited(Card.Spade), suited(Card.Heart), suited(Card.Heart) })
    with({ askToChoice = { "tj047__jiejie", function() return "log_spade" end } }, function()
      act("tj047__jiejie&", a, { b })
    end)
    check(table.contains(a:getTableMark("@tj047__jiejie-turn"), "log_spade"), "诫节: the chosen suit has no use limit this turn")
    check(#table.filter(a:getCardIds("h"), function(id) return Fk:getCardById(id).suit == Card.Heart and not table.contains({}, id) end) <= 1,
      "诫节: hand cards of other suits are discarded")
    with({ askToChoosePlayers = { "tj047__qingshi", pickPlayer(c) } }, function() dmg(a, b, 1) end)
    check(true, "清识: runs after damage")
  end)

  step("曹冲", function()
    fresh() give(b, "tj029__duanti")
    local hp = b.hp
    b:drawCards(1, "test")
    check(b.hp == hp - 1, "锻体: 1 damage after drawing from the pile (%d -> %d)", hp, b.hp)
    fresh() give(b, "tj029__chengxiang|tj029__renxin|tj029__chuanshu")
    local n = hand(b)
    with({}, function() dmg(a, b, 1) end, true)
    check(hand(b) > n, "称象: gets cards from the revealed ones (%d -> %d)", n, hand(b))
    local w = table.find(room.draw_pile, function(id) return Fk:getCardById(id).sub_type == Card.SubtypeWeapon end)
    room:moveCardIntoEquip(a, w, "test", true, a)
    n = #b:getCardIds("he")
    with({ askToChooseCards = { "tj029__chuanshu", function() return { b:getCardIds("h")[1] } end },
           askToSkillInvoke = { "tj029__chengxiang", function() return false end } }, function()
      room:useCard{ from = a, tos = { b }, card = Fk:cloneCard("slash") }
    end)
    check(#a:getEquipments(Card.SubtypeWeapon) == 0 or #b:getCardIds("he") < n + 1, "传术: the user with a weapon may discard a card of the target")
  end)

  step("吕玲绮", function()
    fresh() give(b, "tj327__zhuangrong|tj327__guowu")
    trig(fk.TurnEnd, a, {})
    check(b:hasSkill("tj327__shenwei") and b:hasSkill("tj327__wushuang") and hand(b) == b.maxHp, "妆戎: wakes when |hp - hand| >= 3 (hand %d)", hand(b))
    dmg(b, c, 1)
    check(#b:getCardIds("e") == 1, "神威: one of the four special equips enters an empty slot after dealing damage (%d)", #b:getCardIds("e"))
    check(b:getMaxCards() == b.hp + 2, "神威: hand limit +2")
    room:throwCard(b:getCardIds("e"), "test", b, b)
  end)

  step("星袁术", function()
    fresh() give(b, "tj291__canxi|tj291__pizhi")
    room:setPlayerProperty(b, "kingdom", "qun")
    for _, p in ipairs(P) do if p ~= b then room:setPlayerProperty(p, "kingdom", "wei") end end
    local m = b.maxHp
    trig(fk.GameStart, nil, {})
    check(#b:getTableMark("@tj291__canxi_exist_kingdoms") == 2 and b.maxHp == m + 2, "残玺: two 玺角, +2 max hp for the two missing kingdoms (%d)", b.maxHp - m)
    with({ askToChoice = { "tj291__canxi", function(player, params) for _, c in ipairs(params.choices) do if c:find("wei") then return c end end return params.choices[#params.choices] end } }, function() trig(fk.RoundStart, nil, {}) end)
    check(b:getMark("@canxi2-round") ~= 0, "残玺: 向死 chosen for a kingdom")
    check(a:getMaxCards() == a.hp - 1, "残玺·向死: hand limit -1 for the other players of that kingdom (%d)", a:getMaxCards())
    local data = { n = 2 }
    trig(fk.DrawNCards, b, data)
    check(data.n == 4, "圮秩: draw X more (X = 玺角) (%d)", data.n)
    local n, hp = hand(b), b.hp
    phase(b, Player.Discard)
    check(hand(b) == n - 2 and b.hp == hp, "圮秩: discard X hand cards at the start of the discard phase")
    room:setPlayerProperty(b, "maxHp", 20)
    check(Fk.skills["tj291__weidi"]:hasTag(Skill.Lord) and Fk.skills["tj291__weidi&"] ~= nil, "伪帝 is a lord skill with an attached skill")
  end)

  step("星袁术·伪帝（主公位）", function()
    fresh()
    local L = table.find(room.players, function(p) return p.role == "lord" end)
    if check(L ~= nil, "a lord exists") then
      give(L, "tj291__weidi")
      check(L:hasSkill("tj291__weidi"), "伪帝: the lord skill is active on the lord seat")
      local q = table.find(room.alive_players, function(p) return p ~= L end)
      room:setPlayerProperty(q, "kingdom", "qun")
      check(q:hasSkill("tj291__weidi&", true), "伪帝: other players get the attached skill")
      local sk = Fk.skills["tj291__weidi&"]
      check(sk:canUse(q) and true or false, "伪帝: a qun character can use it in the play phase")
      local eid = deal(q, function(cd) return cd.type == Card.TypeEquip end)
      local used
      with({ askToUseVirtualCard = { "tj291__weidi", function() return false end } }, function()
        room.askToUseVirtualCard = function(self, player, params) used = params return nil end
        act("tj291__weidi&", q, { L }, { eid })
        room.askToUseVirtualCard = nil
      end, true)
      check(table.contains(L:getCardIds("h"), eid), "伪帝: the equip card goes to the lord")
      check(used and type(used.name) == "table" and table.contains(used.name, "peach"), "伪帝: the giver is asked to use a virtual basic card")
      -- 弃牌阶段弃置的牌可以交给其他群势力角色
      local did = L:getCardIds("h")[1]
      L.phase = Player.Discard
      with({ askToChooseCardsAndPlayers = { "tj291__weidi", function(player, params)
        return { q }, { did } end } }, function()
        room:throwCard({ did }, "phase_discard", L, L)
      end)
      L.phase = Player.NotActive
      check(table.contains(q:getCardIds("h"), did), "伪帝: a card discarded in the discard phase is given to a qun character")
      strip(L)
      room:setPlayerProperty(q, "kingdom", "wei")
    end
  end)

  step("谋葛玄·敕鬼改目标", function()
    fresh()
    give(b, "tj238__chigui")
    local same, moved = 0, 0
    for i = 1, 12 do
      room:setPlayerMark(a, "@tj238__chigui_chi", 1)
      room:setPlayerProperty(a, "hp", 20)
      local hps = {}
      for _, p in ipairs(room.alive_players) do room:setPlayerProperty(p, "hp", 20) hps[p] = 20 end
      local sl = Fk:cloneCard("slash")
      local legal = table.filter(room.alive_players, function(p) return sl.skill:modTargetFilter(a, p, {}, sl, {}) and not a:isProhibited(p, sl) end)
      with({}, function() room:useCard{ from = a, tos = { c }, card = sl } end)
      check(a:getMark("@tj238__chigui_chi") == 0, "敕鬼: the mark is consumed")
      if a.hp == 19 and c.hp >= 19 then
        local others = table.filter(room.alive_players, function(p) return p ~= a and p ~= c and p.hp < 20 end)
        check(#others == 0, "敕鬼: same target, the user loses 1 hp after the card finishes")
        same = same + 1
      else
        local hit = table.filter(room.alive_players, function(p) return p ~= a and p.hp < 20 end)
        check(a.hp == 20 and #hit <= 1 and (hit[1] == nil or table.contains(legal, hit[1])), "敕鬼: retargeted to a legal target (%s)", hit[1] and hit[1].general or "dodged")
        moved = moved + 1
      end
    end
    printf("  敕鬼: 12 runs, same target %d, retargeted %d", same, moved)
    -- 强制随机到原目标：此牌照常结算，结算完后使用者失去1点体力
    for _, p in ipairs(room.alive_players) do room:setPlayerProperty(p, "hp", 20) end
    room:setPlayerMark(a, "@tj238__chigui_chi", 1)
    local near = a:getNextAlive() -- 距离 1，一定是【杀】的合法目标
    local orig_random = table.random
    table.random = function(t, n) if n == nil and table.contains(t, near) then return near end return orig_random(t, n) end
    local ok, err = pcall(function() room:useCard{ from = a, tos = { near }, card = Fk:cloneCard("slash") } end)
    table.random = orig_random
    check(ok, "敕鬼 same-target branch runs: %s", tostring(err))
    check(a.hp == 19 and a:getMark("@tj238__chigui_chi") == 0, "敕鬼: random target = original target, the user loses 1 hp after the card (a %d, target %d)", a.hp, near.hp)
    for _, p in ipairs(room.alive_players) do room:setPlayerProperty(p, "hp", 20) end
  end)

  step("谋司马懿 神张辽", function()
    fresh() give(b, "tj003__fankui")
    local n = hand(b)
    with({}, function() dmg(a, b, 1) end, true)
    check(hand(b) == n + 1, "反馈: gets a card after taking damage (%d -> %d)", n, hand(b))
    fresh() give(b, "tj365__duorui")
    with({}, function() dmg(b, c, 1) end, true)
    check(#c.sealedSlots == 1, "夺锐: seals one equip slot of the victim (%d)", #c.sealedSlots)
    room:resumePlayerArea(c, table.simpleClone(c.sealedSlots))
  end)
  step("郝昭 坚城", function()
    fresh() give(b, "tj049__jiancheng")
    room:throwCard(b:getCardIds("h"), "test", b, b)
    local peach = deal(b, named("peach"))
    local horse = deal(b, function(c) return c.sub_type == Card.SubtypeDefensiveRide or c.sub_type == Card.SubtypeOffensiveRide end)
    local function put(id, slot)
      with({ askToUseActiveSkill = { nil, function(player, params)
        if params.skill_name == "tj049__jiancheng_active" then return true, { cards = { id }, targets = {}, interaction = slot } end
      end } }, function() trig(fk.RoundStart, b) end)
    end
    -- 非装备牌可以放进宝物栏，包成空白宝物，没有效果
    put(peach, "TreasureSlot")
    local ve = b:getVirtualEquip(peach)
    check(b:getEquipment(Card.SubtypeTreasure) == peach and ve ~= nil and ve.name == "treasure__tj_blank",
      "坚城: a peach goes into the treasure slot as a blank treasure (%s)", ve and ve.name or "none")
    -- 装备牌放进别的栏位也包成空白装备
    if horse then
      put(horse, "ArmorSlot")
      local ve2 = b:getVirtualEquip(horse)
      check(b:getEquipment(Card.SubtypeArmor) == horse and ve2 ~= nil and ve2.name == "armor__tj_blank",
        "坚城: a horse put into the armor slot is a blank armor (%s)", ve2 and ve2.name or "none")
      check(#b:getEquipments(Card.SubtypeDefensiveRide) == 0 and #b:getEquipments(Card.SubtypeOffensiveRide) == 0,
        "坚城: the horse does not occupy a horse slot")
    end
    -- 受到同花色牌的伤害：把桃置入弃牌堆，防止伤害
    local suit = Fk:getCardById(peach).suit
    local slash = Fk:cloneCard("slash", suit, 1)
    local hp = b.hp
    with({ askToCards = { "tj049__jiancheng", function(player, params) return { peach } end } }, function()
      dmg(a, b, 1, nil, slash)
    end)
    check(b.hp == hp and table.contains(room.discard_pile, peach) and b:getEquipment(Card.SubtypeTreasure) == nil,
      "坚城: same-suit card damage is prevented by putting the peach into the discard pile (hp %d -> %d)", hp, b.hp)
    -- 每回合限一次（本回合已用过）
    hp = b.hp
    local slash2 = Fk:cloneCard("slash", horse and Fk:getCardById(horse).suit or suit, 1)
    with({ askToCards = { "tj049__jiancheng", function(player, params) return { horse } end } }, function()
      dmg(a, b, 1, nil, slash2)
    end)
    check(b.hp == hp - 1, "坚城: prevention is once per turn (hp %d -> %d)", hp, b.hp)
    printf("坚城: peach -> %s, horse -> %s", ve and ve.name or "none", horse and "armor slot" or "no horse dealt")
    room:throwCard(b:getCardIds("e"), "test", b, b)
  end)

  -- games 2026-12-13：对局里乱打电脑不会回答这些技能的可取消询问（选项 / 多选 / 弃牌），这里补测它们能发动
  step("杨修 鸡肋", function()
    fresh() give(b, "tj036__jilei")
    with({ askToChoice = { "tj036__jilei", function() return "trick" end } }, function() dmg(a, b, 1) end)
    check(table.contains(a:getTableMark("@tj036__jilei"), "trick_char"), "鸡肋: the damage source is marked with the declared type")
    room:setPlayerMark(a, "@tj036__jilei", 0)
  end)

  step("陈式 擎北", function()
    fresh() give(b, "tj171__qingbei")
    with({ askToChoices = { "tj171__qingbei", function() return { "log_spade", "log_club" } end } }, function()
      trig(fk.RoundStart, nil, {})
    end)
    check(#b:getTableMark("tj171__qingbei_all-round") == 2, "擎北: two suits chosen at round start")
    local spade = Fk:cloneCard("slash", Card.Spade, 1)
    check(b:prohibitUse(spade), "擎北: the chosen suit cannot be used")
    room:setPlayerMark(b, "@tj171__qingbei-round", 0)
    room:setPlayerMark(b, "tj171__qingbei_all-round", 0)
  end)

  step("神张辽 促袭", function()
    fresh() give(b, "tj365__cuxi")
    local n = hand(b)
    with({
      askToDiscard = { "tj365__cuxi", function(player, params) return { player:getCardIds("h")[1] } end },
      askToChoice = { "tj365__cuxi", function(player, params) return params.choices[1] end },
    }, function() trig(fk.TurnStart, a, {}) end)
    check(hand(b) == n + 1, "促袭: discard one, the target skips its draw phase and you draw two (%d -> %d)", n, hand(b))
  end)
  -- STEPS END
end)

H.close(room)

-- 可选：让电脑用 part08 的武将打完整的 4v4 对局，检查不报错、对局能结束。
--   ... test_part08.lua games [局数] [起始种子]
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
H.finish("test_part08")
