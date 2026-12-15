-- part13 的测试（9 个武将：陈寿、谋小乔、全琮、周妃、许贡、谋张让、谋卢植、族荀采、王越）
--   TUJIAN_EXTRA_PART=part13 SGS4V4_TEST_EXTRA=tujian timeout 300 python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part13.lua 2>&1 | head -c 6000
--   末尾加 games [局数] [起始种子] 可让电脑用这 9 个武将打完整对局（只查不报错、能结束）
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf

-- init.lua 里的 TUJIAN_EXTRA_PART 在测试沙箱里可能不起作用，part13 没被加载时手动装成一个临时包。
if not Fk.generals["tj342__zuxuncai"] then
  local ext = Package:new("tujian_part13")
  ext.extensionName = "tujian"
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part13/skills")
    require("packages.tujian.pkg.part13.generals")(ext)
    Fk:loadPackage(ext)
  end, debug.traceback)
  check(ok, "part13 loads: %s", tostring(err))
end

local room = H.newRoom{ scripted = true, seed = 7 }
local function step(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  check(ok, "%s runs without error: %s", name, tostring(err))
end
local function strip(p)
  local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
  if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
end

-- 登记检查（registration）
local part_generals = {}
do
  local fake = { name = "tujian", extensionName = "tujian", addGeneral = function(_, g) table.insert(part_generals, g.name) end,
    loadCardSkels = function() end, addCardSpec = function() end }
  local orig = Fk.loadTranslationTable
  Fk.loadTranslationTable = function() end
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part13/generals.lua")(fake) end)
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
printf("part13: %d generals, %d skills registered", #part_generals, count_s)
check(#part_generals == 8, "all 8 generals are listed (%d)", #part_generals)

H.run(room, function()
  for _, p in ipairs(room.players) do
    strip(p)
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  local P = table.simpleClone(room.players)
  local a, b, c, d, e = P[1], P[2], P[3], P[4], P[5]
  local function give(p, skills) room:handleAddLoseSkills(p, skills, nil, false, true) end
  local function take(p, skills) room:handleAddLoseSkills(p, "-" .. skills:gsub("|", "|-"), nil, false, true) end
  local function hand(p) return p:getHandcardNum() end
  local function trig(ev, target, data) return room.logic:trigger(ev, target, data or {}) end
  local function clearHand(p) room:throwCard(p:getCardIds("hej"), "test", p, p) end
  local function fresh()
    for _, p in ipairs(P) do
      for _, pile in pairs(table.simpleClone(p.special_cards)) do
        if #pile > 0 then room:moveCardTo(pile, Card.DiscardPile, nil, fk.ReasonJustMove, "test") end
      end
      clearHand(p)
      for name, _ in pairs(table.simpleClone(p.mark)) do room:setPlayerMark(p, name, 0) end
      if #p.sealedSlots > 0 then room:resumePlayerArea(p, table.simpleClone(p.sealedSlots)) end
      if p.chained then p:setChainState(false) end
      p:drawCards(4, "test")
      p.drank = 0
      room:broadcastProperty(p, "drank")
      if p.shield > 0 then room:changeShield(p, -p.shield) end
      room:setPlayerProperty(p, "maxHp", 20)
      room:setPlayerProperty(p, "hp", 20)
    end
  end
  --- 从牌堆里找一张符合条件的牌交给 p
  local function deal(p, pred)
    local id = table.find(room.draw_pile, function(i) return pred(Fk:getCardById(i)) end)
    if id then room:obtainCard(p, id, true, fk.ReasonJustMove, p, "test") end
    return id
  end
  local function print_(name, suit, number)
    return room:printCard(name, suit, number).id
  end
  --- 临时替换房间的询问函数，fn 执行完恢复
  local function with(overrides, fn)
    for k, v in pairs(overrides) do room[k] = v end
    local ok, err = xpcall(fn, debug.traceback)
    for k, _ in pairs(overrides) do room[k] = nil end
    check(ok, "scripted branch runs without error: %s", tostring(err))
  end
  local YES = function() return true end
  local function firstTargets(self, player, params)
    local t = {}
    for i = 1, math.max(params.min_num or 1, 1) do t[i] = params.targets[i] end
    return t
  end
  --- 在房间协程里直接执行一个主动技的效果
  local function act(skill, from, tos, cards, interaction)
    local sk = Fk.skills[skill]
    if interaction then sk.interaction = { data = interaction } end
    sk:onUse(room, { from = from, tos = tos or {}, cards = cards or {} })
  end

  --- 测试里没有回合 / 轮次事件，按“本回合 / 本轮”查事件的技能查不到东西；临时改成查整局
  local function wholeGame(fn)
    local orig = room.logic.getEventsOfScope
    room.logic.getEventsOfScope = function(self, t, n, f, scope)
      return GameLogic.getEventsOfScope(self, t, n, f, Player.HistoryGame)
    end
    local ok, err = xpcall(fn, debug.traceback)
    room.logic.getEventsOfScope = orig
    check(ok, "whole-game scope branch runs without error: %s", tostring(err))
  end
  local function choose(skill_map)
    -- skill_name -> 回答（字符串或函数）；其余走默认
    return function(self, player, params)
      local v = skill_map[params.skill_name]
      if type(v) == "function" then return v(params, player) end
      if v ~= nil then return v end
      return Room.askToChoice(self, player, params)
    end
  end

  step("谋小乔", function()
    fresh() give(a, "tj201__hongyan")
    local sp = print_("slash", Card.Spade, 7)
    room:obtainCard(a, sp, true, fk.ReasonJustMove, a, "test")
    check(Fk:getCardById(sp).suit == Card.Heart, "红颜: a ♠ hand card counts as ♥")
    room:obtainCard(b, sp, true, fk.ReasonJustMove, b, "test")
    check(Fk:getCardById(sp).suit == Card.Spade, "红颜: back to ♠ outside her hand")
    local hc = a:getMaxCards()
    local armor = print_("eight_diagram", Card.Heart, 2)
    room:moveCardIntoEquip(a, armor, "test", true, a)
    check(a:getMaxCards() == hc + 1, "红颜: +1 hand limit per ♥ equip (%d -> %d)", hc, a:getMaxCards())
    -- 改判
    local h = print_("jink", Card.Heart, 3)
    room:moveCards{ ids = { h }, toArea = Card.DrawPile, moveReason = fk.ReasonJustMove, drawPilePosition = 1 }
    local judge = { who = b, reason = "test", pattern = "." }
    with({ askToChoice = choose{ tj201__hongyan = "log_club" } }, function()
      room:judge(judge)
    end)
    check(judge.card and judge.card.suit == Card.Club, "红颜: a ♥ judge result is changed to the named suit (%s)", judge.card and judge.card:getSuitString() or "nil")
    -- 失去牌：♥ 摸一张，每回合一次
    room:setPlayerMark(a, "tj201__hongyan_drawn-turn", 1)
    clearHand(a)
    room:setPlayerMark(a, "tj201__hongyan_drawn-turn", 0)
    local h1, h2 = print_("peach", Card.Heart, 4), print_("peach", Card.Heart, 5)
    room:obtainCard(a, { h1, h2 }, true, fk.ReasonJustMove, a, "test")
    room:throwCard(h1, "test", a, a)
    check(hand(a) == 2, "红颜: losing a ♥ shows it and draws 1 (%d)", hand(a))
    room:throwCard(h2, "test", a, a)
    check(hand(a) == 1, "红颜: only once per turn (%d)", hand(a))
    take(a, "tj201__hongyan")
    -- 天香
    fresh() give(a, "tj201__tianxiang")
    local th, ts = print_("peach", Card.Heart, 6), print_("slash", Card.Club, 6)
    room:obtainCard(a, { th, ts }, true, fk.ReasonJustMove, a, "test")
    local pick
    with({
      askToChooseCardsAndPlayers = function(self, player, params) return { b }, { th, ts } end,
      askToChooseCard = function(self, player, params) return pick end,
    }, function()
      pick = th
      room:damage{ from = c, to = a, damage = 1, skillName = "test" }
      check(a.hp == 20 and b.hp == 19 and table.contains(b:getCardIds("h"), th), "天香♥: b takes the ♥ card and the damage (a %d, b %d)", a.hp, b.hp)
      room:obtainCard(a, th, true, fk.ReasonJustMove, a, "test")
      pick = ts
      room:damage{ from = c, to = a, damage = 1, skillName = "test" }
      check(a.hp == 19 and table.contains(b:getTableMark("@tj201__tianxiang-turn"), "basic"), "天香非♥: you still take the damage, b may not use basic hand cards (a %d)", a.hp)
    end)
    check(b:prohibitUse(Fk:getCardById(ts)), "天香非♥: b cannot use the basic card in hand")
    take(a, "tj201__tianxiang")
    -- 媦婉
    fresh() give(a, "tj201__weiwan")
    clearHand(b)
    local w1, w2, w3 = print_("slash", Card.Spade, 2), print_("jink", Card.Heart, 2), print_("peach", Card.Club, 2)
    room:obtainCard(b, { w1 }, true, fk.ReasonJustMove, b, "test")
    act("tj201__weiwan", a, { b })
    check(b.hp == 19 and table.contains(a:getCardIds("h"), w1), "媦婉1: one card -> it loses 1 hp")
    room:obtainCard(b, { w1, w2 }, true, fk.ReasonJustMove, b, "test")
    act("tj201__weiwan", a, { b })
    check(table.contains(a:getTableMark("tj201__weiwan_free-turn"), b.id), "媦婉2: two cards -> no distance/times limit on it")
    room:obtainCard(b, { w1, w2, w3, print_("duel", Card.Diamond, 2) }, true, fk.ReasonJustMove, b, "test")
    act("tj201__weiwan", a, { b })
    check(hand(b) == 1 and table.contains(a:getTableMark("tj201__weiwan_ban-turn"), b.id), "媦婉3: four suits -> takes three (left %d)", hand(b))
    check(a:isProhibited(b, Fk:cloneCard("slash")), "媦婉3: cannot use cards on it")
    -- 回归（games 2026-12-13）：【闪电】转移时以 from = nil 检查禁止，曾报 nil 索引
    local ok = pcall(function() return b:isProhibitedTarget(Fk:cloneCard("lightning")) end)
    check(ok, "媦婉: prohibit check with no user (lightning moving) does not error")
    take(a, "tj201__weiwan")
  end)

  step("全琮", function()
    fresh() give(a, "tj224__yaoming")
    clearHand(b)
    local one = print_("jink", Card.Diamond, 9)
    room:obtainCard(b, one, true, fk.ReasonJustMove, b, "test")
    local na = hand(a)
    with({ askToSkillInvoke = YES, askToChoice = choose{ tj224__yaoming = "tj224__yaoming_equip_other" } }, function()
      room:throwCard(one, "test", b, b)
    end)
    check(hand(a) == na + 1 and hand(b) == 1, "邀名: both draw one (a %d, b %d)", hand(a) - na, hand(b))
    check(#b:getCardIds("e") == 1, "邀名②: it uses a random equip from the pile (%d)", #b:getCardIds("e"))
    check(table.contains(a:getTableMark("tj224__yaoming_ban-round"), b.id), "邀名②: no more 邀名 on it this round")
    -- ①
    clearHand(c)
    local eq = print_("chitu", Card.Heart, 5)
    room:moveCardIntoEquip(c, eq, "test", true, c)
    local one2 = print_("jink", Card.Diamond, 10)
    room:obtainCard(c, one2, true, fk.ReasonJustMove, c, "test")
    with({ askToSkillInvoke = YES, askToChoice = choose{ tj224__yaoming = "tj224__yaoming_disc_other" } }, function()
      room:throwCard(one2, "test", c, c)
    end)
    check(#c:getCardIds("e") == 0 and c:getMark("@tj224__yaoming_dmg") == 1, "邀名①: its field card is discarded and its next damage is +1")
    room:damage{ from = c, to = d, damage = 1, skillName = "test" }
    check(d.hp == 18 and c:getMark("@tj224__yaoming_dmg") == 0, "邀名①: next damage +1 once (d %d)", d.hp)
    take(a, "tj224__yaoming")
    -- 振赡
    fresh() give(a, "tj224__zhenshan")
    local e1 = print_("dilu", Card.Club, 5)
    room:moveCardIntoEquip(a, e1, "test", true, a)
    with({ askToChoice = choose{ tj224__zhenshan = "tj224__zhenshan_lightning" } }, function()
      room:throwCard(e1, "test", a, a)
    end)
    check(a:hasDelayedTrick("lightning") and a:getMark("@@tj224__zhenshan_prevent") == 1, "振赡①: the equip becomes 闪电 on you, next damage prevented")
    room:damage{ from = b, to = a, damage = 1, skillName = "test" }
    check(a.hp == 20 and a:getMark("@@tj224__zhenshan_prevent") == 0, "振赡①: the next damage is prevented (%d)", a.hp)
    local e2 = print_("zixing", Card.Diamond, 13)
    room:moveCardIntoEquip(a, e2, "test", true, a)
    clearHand(c)
    local na2 = hand(a)
    room:throwCard(e2, "test", a, a) -- ① 不可选（已有闪电）→ 只能选②
    check(a.shield == 1 and a:getMark("@@tj224__zhenshan_swap") == 1, "振赡②: 1 shield (%d), swap at the end of the phase", a.shield)
    trig(fk.TurnEnd, b, {})
    check(hand(a) == 0 and hand(c) == na2, "振赡②: swapped hands with the player with the fewest (a %d, c %d)", hand(a), hand(c))
    take(a, "tj224__zhenshan")
  end)

  step("周妃", function()
    fresh() give(a, "tj246__chuchu")
    room:damage{ from = b, to = a, damage = 2, skillName = "test" }
    check(#a:getPile("tj246__kong") == 1 and hand(b) == 3, "楚楚: the source puts a card into 箜")
    check(a.hp == 20 or a.hp == 18, "楚楚: 2 damage -> judge, red prevents it (hp %d)", a.hp)
    take(a, "tj246__chuchu")
    -- 良缘
    give(a, "tj246__liangyuan")
    local old = room.current
    room.current = b
    with({ askToChooseCards = function(self, player, params)
      -- 结束阶段该角色挑选要拿回的“良缘”牌：全拿
      if params.prompt == "#tj246__liangyuan-take" then return table.simpleClone(params.flag.card_data[1][2]) end
      return table.slice(params.target:getCardIds("he"), 1, 3)
    end }, function()
      b.phase = Player.Start
      trig(fk.EventPhaseStart, b, { phase = Player.Start })
      check(#b:getPile("tj246__liangyuan_pile") == 2 and hand(b) == 1, "良缘: 2 of the current player's cards go onto its general")
      room:loseHp(a, 1, "test")
      check(#b:getPile("tj246__liangyuan_pile") == 3, "良缘: after losing hp, X = 箜 count (1) more cards go up (%d)", #b:getPile("tj246__liangyuan_pile"))
      b.phase = Player.Finish
      trig(fk.EventPhaseStart, b, { phase = Player.Finish })
      b.phase = Player.NotActive
      check(#b:getPile("tj246__liangyuan_pile") == 0 and hand(b) == 3, "良缘: at its finish phase it takes the rest back (%d)", hand(b))
    end)
    room.current = old
    take(a, "tj246__liangyuan")
    -- 灵箜
    fresh() give(a, "tj246__lingkong")
    with({ askToChoosePlayers = function(self, player, params) return { c } end }, function()
      local nc = hand(c)
      d:addToPile("tj246__test", d:getCardIds("h")[1], true, "test")
      check(hand(c) == nc + 1, "灵箜: a card put on a general -> chosen player draws 1")
      room:obtainCard(d, d:getPile("tj246__test"), true, fk.ReasonPrey, d, "test")
      check(hand(c) == nc, "灵箜: a card taken from a general -> chosen player discards 1 (%d)", hand(c))
      a:addToPile("tj246__kong", a:getCardIds("h")[1], true, "test")
      -- X = 1：让 c 只剩一张手牌
      room:throwCard(table.slice(c:getCardIds("h"), 2), "test", c, c)
      room:setPlayerProperty(c, "hp", 19)
      local old2 = room.current
      room.current = b
      with({ askToChoice = choose{ tj246__lingkong = "tj246__lingkong_recover" } }, function()
        b.phase = Player.Finish
        trig(fk.EventPhaseStart, b, { phase = Player.Finish })
        b.phase = Player.NotActive
      end)
      room.current = old2
      check(c.hp == 20, "灵箜: at finish, a player with X hand cards recovers 1 (%d)", c.hp)
    end)
    take(a, "tj246__lingkong")
  end)

  step("许贡", function()
    fresh() give(a, "tj248__ansha|tj248__yechou")
    clearHand(a)
    local ci = print_("jink", Card.Spade, 5)
    room:obtainCard(a, ci, true, fk.ReasonJustMove, a, "test")
    with({ askToCards = function(self, player, params) return { ci } end }, function()
      trig(fk.RoundStart, nil, {})
    end)
    check(table.contains(a:getPile("tj248__ci"), ci), "暗杀: a card is put face down as 刺")
    -- ②：回合结束时摸至该角色空装备栏数
    trig(fk.TurnEnd, b, {})
    check(hand(a) == 5, "暗杀②: draws up to the 5 empty equip slots of the turn player (%d)", hand(a))
    -- ①
    local same = print_("slash", Card.Spade, 5)
    room:obtainCard(b, same, true, fk.ReasonJustMove, b, "test")
    local slashName = Fk.all_card_types["stab__slash"] and "stab__slash" or "slash"
    with({
      askToUseVirtualCard = function(self, player, params)
        local cd = Fk:cloneCard(slashName)
        cd.skillName = "tj248__ansha"
        return { from = player, tos = { e }, card = cd, extraUse = true }
      end,
      askToSkillInvoke = YES,
    }, function()
      room:throwCard(same, "test", b, b)
    end)
    check(e.hp == 19, "暗杀①: same suit+number into the discard pile -> 刺杀 (e %d)", e.hp)
    check(#a:getTableMark("@$tj248__ci_open") == 0, "暗杀①: damage dealt -> 刺 face down again")
    -- 业仇：刺数 = 体力
    room:setPlayerProperty(a, "hp", 1)
    local lost
    with({ askToSkillInvoke = YES, askToChoosePlayers = function() return { e } end,
      loseHp = function(self, p, n) lost = n end }, function()
      e.phase = Player.Finish
      trig(fk.EventPhaseStart, e, { phase = Player.Finish })
      e.phase = Player.NotActive
    end)
    check(lost == 19 and #e:getAvailableEquipSlots() == 0, "业仇: no matching card -> lose all hp (%s) and all equip slots sealed", tostring(lost))
    check(a:usedSkillTimes("tj248__yechou", Player.HistoryGame) == 1, "业仇: limited skill used")
    take(a, "tj248__ansha|tj248__yechou")
  end)

  step("谋张让", function()
    fresh() give(a, "tj305__luanzheng")
    local s = print_("slash", Card.Club, 8)
    local same = print_("jink", Card.Diamond, 8)
    room:obtainCard(a, same, true, fk.ReasonJustMove, a, "test")
    room:obtainCard(b, s, true, fk.ReasonJustMove, b, "test")
    with({ askToCards = function(self, player, params)
      if params.skill_name == "tj305__luanzheng" then return { same } end
      return Room.askToCards(self, player, params)
    end }, function()
      room:useCard{ from = b, tos = { c }, card = Fk:getCardById(s) }
    end)
    check(c.hp == 20 and b.hp == 19, "乱政①: the slash is void and the target uses it back on the user (b %d, c %d)", b.hp, c.hp)
    check(not table.contains(a:getCardIds("h"), same), "乱政①: the same-number card is recast")
    check(a:getSwitchSkillState("tj305__luanzheng") == fk.SwitchYin, "乱政: switched to ②")
    local ex = print_("ex_nihilo", Card.Heart, 7)
    local c6, c8 = print_("jink", Card.Heart, 6), print_("jink", Card.Heart, 8)
    room:obtainCard(a, { c6, c8 }, true, fk.ReasonJustMove, a, "test")
    room:obtainCard(b, ex, true, fk.ReasonJustMove, b, "test")
    local nb = hand(b)
    with({ askToCards = function(self, player, params)
      if params.skill_name == "tj305__luanzheng" then
        return { params.prompt:startsWith("#tj305__luanzheng-yin1") and c6 or c8 }
      end
      return Room.askToCards(self, player, params)
    end }, function()
      room:useCard{ from = b, tos = { b }, card = Fk:getCardById(ex) }
    end)
    check(hand(b) == nb - 1 and table.contains(a:getCardIds("h"), ex), "乱政②: 无中生有 (7) is void and taken by 张让 (b %d->%d)", nb, hand(b))
    -- games2 2026-12-13：反用【借刀杀人】时没给副目标，collateral.lua:56 报错
    fresh()
    check(a:getSwitchSkillState("tj305__luanzheng") == fk.SwitchYang, "乱政: back to ①")
    local col = print_("collateral", Card.Club, 12)
    local same12 = print_("jink", Card.Diamond, 12)
    local wb, wc = print_("crossbow", Card.Club, 1), print_("crossbow", Card.Diamond, 1)
    room:moveCardIntoEquip(b, wb, "test", false, b)
    room:moveCardIntoEquip(c, wc, "test", false, c)
    room:obtainCard(a, same12, true, fk.ReasonJustMove, a, "test")
    room:obtainCard(b, col, true, fk.ReasonJustMove, b, "test")
    local ok2, err2 = pcall(function()
      with({ askToCards = function(self, player, params)
        if params.skill_name == "tj305__luanzheng" then return { same12 } end
        return Room.askToCards(self, player, params)
      end }, function()
        room:useCard{ from = b, tos = { c, d }, card = Fk:getCardById(col) }
      end)
    end)
    check(ok2, "乱政①: reversed 借刀杀人 runs without error: %s", tostring(err2))
    check(table.contains(c:getCardIds("e"), wc), "乱政①: original 借刀 on c is void (c keeps its weapon)")
    check(table.contains(c:getCardIds("h"), wb), "乱政①: c uses 借刀 back on b with a sub-target; b doesn't slash and gives its weapon to c")
    take(a, "tj305__luanzheng")
    -- 结党
    fresh() give(a, "tj305__jiedang")
    local ex2, pe = print_("ex_nihilo", Card.Heart, 9), print_("peach", Card.Heart, 9)
    room:moveCardTo({ ex2, pe }, Card.DiscardPile, nil, fk.ReasonJustMove, "test")
    local na = hand(a)
    wholeGame(function()
      with({
        askToChoice = choose{ tj305__jiedang = function(params)
          if params.prompt == "#tj305__jiedang-effect" then return "ex_nihilo" end
          return "peach"
        end },
        askToUseVirtualCard = function(self, player, params)
          return { from = player, tos = { player }, card = Fk:cloneCard(type(params.name) == "table" and params.name[1] or params.name) }
        end,
      }, function()
        trig(fk.TurnEnd, b, {})
      end)
    end)
    check(hand(a) == na + 4, "结党: 无中生有 effect on 桃's target (self) +2, combination +2 (%d)", hand(a) - na)
    take(a, "tj305__jiedang")
    -- 炎恐：转给体力唯一最多的角色
    fresh() give(a, "tj305__yankong")
    room:setPlayerProperty(c, "maxHp", 25)
    room:setPlayerProperty(c, "hp", 25)
    with({ askToChoice = choose{ tj305__yankong = "tj305__yankong_hp" } }, function()
      room:damage{ from = b, to = a, damage = 1, skillName = "test" }
    end)
    check(a.hp == 20 and c.hp == 24, "炎恐①: the damage is moved to the unique highest-hp player (a %d, c %d)", a.hp, c.hp)
    check(table.contains(a:getTableMark("tj305__yankong_used-round"), 1), "炎恐: option ① used this round")
    take(a, "tj305__yankong")
  end)

  step("谋卢植", function()
    local R = require "packages.tujian.pkg.part13.ren_util"
    fresh() give(a, "tj321__mingren|tj321__zhenliang")
    local n = hand(a)
    trig(fk.GameStart, nil, {})
    check(hand(a) == n + 2 and #a:getPile("tj321__ren") == 1 and #R.hidden(a) == 1, "明任: draw 3, one card face down as 任")
    -- 换成已知的“任”：♣ 基本牌
    room:moveCardTo(a:getPile("tj321__ren"), Card.DiscardPile, nil, fk.ReasonJustMove, "test")
    local ren = print_("slash", Card.Club, 3)
    R.cover(a, ren, "test")
    local club = print_("jink", Card.Club, 9)
    room:obtainCard(b, club, true, fk.ReasonJustMove, b, "test")
    local nb = hand(b)
    local top = room.draw_pile[1]
    -- 明任强制替换（用户 2026-12-13）：贞良明置“任”后必须换，这里选牌堆顶
    with({ askToSkillInvoke = YES, askToChoice = choose{ tj321__mingren = "tj321__mingren_top" } }, function()
      room:throwCard(club, "test", b, b)
    end)
    check(hand(b) == nb + 1, "贞良①: same-suit discard -> 任 revealed, the discarder draws 2 (%d)", hand(b) - nb)
    check(a:getSwitchSkillState("tj321__zhenliang") == fk.SwitchYin, "贞良: switched to ②")
    check(table.contains(a:getCardIds("h"), ren) and table.contains(R.hidden(a), top), "明任: the revealed 任 must be replaced (top card; old 任 to hand)")
    -- ②：类别相同
    local t = Fk:getCardById(top).type
    local same = table.find(room.draw_pile, function(i) return Fk:getCardById(i).type == t and Fk:getCardById(i).trueName ~= "jink" and Fk:getCardById(i).trueName ~= "nullification" end)
    local hb = b.hp
    room:obtainCard(c, same, true, fk.ReasonJustMove, c, "test")
    with({ askToSkillInvoke = YES }, function()
      room:responseCard{ from = c, card = Fk:getCardById(same) }
    end)
    check(c.hp == 19, "贞良②: a played card of the same type as 任 -> 1 damage to its user (%d)", c.hp)
    take(a, "tj321__mingren|tj321__zhenliang")
    -- 司兵（part06 的文件）
    fresh() give(a, "tj321__sibing")
    local red = print_("peach", Card.Heart, 11)
    room:obtainCard(a, red, true, fk.ReasonJustMove, a, "test")
    with({ askToDiscard = function(self, player, params)
      if params.skill_name == "tj321__sibing" and player == a then return { red } end
      return {}
    end }, function()
      room:useVirtualCard("slash", nil, a, { b }, "test", true)
    end)
    check(not table.contains(a:getCardIds("h"), red) and b.hp == 19, "司兵①: discard red cards, target cannot respond (b %d)", b.hp)
    -- ②：未造成伤害（用〖振赡〗的防伤标记挡掉）
    room:setPlayerMark(a, "@@tj224__zhenshan_prevent", 1)
    local blk = print_("slash", Card.Spade, 11)
    room:obtainCard(a, blk, true, fk.ReasonJustMove, a, "test")
    local hc = c.hp
    with({ askToChooseCardsAndPlayers = function(self, player, params)
      if params.skill_name == "tj321__sibing" then return { c }, { blk } end
      return {}, {}
    end }, function()
      room:useVirtualCard("slash", nil, b, { a }, "test", true)
    end)
    check(a.hp == 20 and c.hp == hc - 1, "司兵②: no damage to you -> discard a black card and slash (c %d -> %d)", hc, c.hp)
    take(a, "tj321__sibing")
  end)

  step("族荀采", function()
    local x = P[6]
    fresh() give(x, "tj342__lieshi")
    local j1 = print_("jink", Card.Diamond, 2)
    local s1 = print_("slash", Card.Spade, 2)
    room:obtainCard(x, j1, true, fk.ReasonJustMove, x, "test")
    room:obtainCard(b, s1, true, fk.ReasonJustMove, b, "test")
    with({ askToChoosePlayers = function() return { b } end }, function()
      act("tj342__lieshi", x, {}, {}, "tj342__lieshi2")
    end)
    check(#x.sealedSlots == 1 and not table.find(x:getCardIds("h"), function(i) return Fk:getCardById(i).trueName == "jink" end),
      "烈誓: seal one equip slot, discard all your 闪")
    check(not table.find(b:getCardIds("h"), function(i) return Fk:getCardById(i).trueName == "slash" end), "烈誓: the other player does the next option (discard all 杀)")
    room:setPlayerMark(x, "@@tj342__haiyin_reversed", 1)
    with({ askToChoosePlayers = function() return { b } end }, function()
      act("tj342__lieshi", x, {}, {}, "tj342__lieshi2")
    end)
    check(b.hp == 19 and b:isJudgeAreaSealed(), "烈誓 reversed: after ② comes ① (fire damage + judge area sealed) (b %d)", b.hp)
    take(x, "tj342__lieshi")
    room:setPlayerMark(x, "@@tj342__haiyin_reversed", 0)
    -- 点盏
    fresh() give(x, "tj342__dianzhan")
    local hs = print_("slash", Card.Heart, 12)
    room:obtainCard(x, hs, true, fk.ReasonJustMove, x, "test")
    local hearts = table.filter(x:getCardIds("h"), function(i) return i ~= hs and Fk:getCardById(i).suit == Card.Heart end)
    wholeGame(function()
      room:useCard{ from = x, tos = { c }, card = Fk:getCardById(hs) }
    end)
    check(c.chained, "点盏①: the only target is chained")
    check(#hearts == 0 or not table.find(hearts, function(i) return table.contains(x:getCardIds("h"), i) end), "点盏②: all ♥ cards recast (%d)", #hearts)
    local nx = hand(x)
    local hs2 = print_("slash", Card.Heart, 13)
    room:obtainCard(x, hs2, true, fk.ReasonJustMove, x, "test")
    wholeGame(function()
      room:useCard{ from = x, tos = { d }, card = Fk:getCardById(hs2) }
    end)
    check(not d.chained and hand(x) == nx, "点盏: only the first ♥ of the round")
    take(x, "tj342__dianzhan")
    if c.chained then c:setChainState(false) end
    -- 还阴
    fresh() give(x, "tj342__haiyin")
    room:setPlayerProperty(x, "hp", 1)
    local orig_random = table.random
    table.random = function(t, n)
      if n == 2 and (#t == 3 or #t == 2) and type(t[1]) == "number" and t[1] <= 3 then return { t[1], t[2] } end
      return orig_random(t, n)
    end
    local ok, err = xpcall(function()
      room:loseHp(x, 1, "test")
    end, debug.traceback)
    check(ok, "还阴 runs: %s", tostring(err))
    check(x.hp == 2 and x:getMark("@@tj342__haiyin_reversed") == 1 and x:getMark("tj342__haiyin_deleted") == 1, "还阴 ①②: options reversed and deleted, hp back to 2 (%d)", x.hp)
    room:setPlayerProperty(x, "hp", 1)
    local nh = hand(x)
    ok, err = xpcall(function()
      room:loseHp(x, 1, "test")
    end, debug.traceback)
    table.random = orig_random
    check(ok, "还阴 runs again: %s", tostring(err))
    check(x.hp == 2 and hand(x) == nh + 4, "还阴 ②③ (① deleted): hp 2, draw 4 (%d, +%d)", x.hp, hand(x) - nh)
    take(x, "tj342__haiyin")
    room:setPlayerMark(x, "@@tj342__haiyin_reversed", 0)
    -- 蹈节
    fresh() give(x, "tj342__daojie")
    local ex = print_("ex_nihilo", Card.Club, 3)
    room:obtainCard(x, ex, true, fk.ReasonJustMove, x, "test")
    wholeGame(function()
      with({ askToChoice = choose{ tj342__daojie = "loseHp" } }, function()
        room:useCard{ from = x, tos = { x }, card = Fk:getCardById(ex) }
      end)
    end)
    check(x.hp == 19 and table.contains(x:getCardIds("h"), ex), "蹈节: lose 1 hp, a clan member (herself) gets the 无中生有 (%d)", x.hp)
    take(x, "tj342__daojie")
  end)

  step("王越", function()
    fresh() give(a, "tj351__shifeng")
    with({ askToSkillInvoke = YES }, function()
      room:useVirtualCard("slash", nil, b, { a }, "test", true)
      check(a.hp == 19 and b.hp == 19, "试锋1: after a damage card on you, 决斗 back on the user (a %d, b %d)", a.hp, b.hp)
      local du = print_("duel", Card.Spade, 1)
      room:obtainCard(c, du, true, fk.ReasonJustMove, c, "test")
      room:useCard{ from = c, tos = { d }, card = Fk:getCardById(du) }
      check(d.hp == 20 and a.hp == 18, "试锋2: another player's 决斗 is redirected to you (a %d, d %d)", a.hp, d.hp)
      check(table.contains(a:getCardIds("h"), du), "试锋2: you get the 决斗 card")
    end)
    take(a, "tj351__shifeng")
    fresh() give(a, "tj351__jiandao")
    local aa = print_("archery_attack", Card.Heart, 1)
    room:obtainCard(a, aa, true, fk.ReasonJustMove, a, "test")
    check(Fk:getCardById(aa).name == "duel", "剑道: damage tricks in hand are 决斗")
    local n = hand(a)
    room:useCard{ from = a, tos = { b }, card = Fk:getCardById(aa) }
    check(b.hp == 19 and hand(a) == n, "剑道: the 决斗 hits and you get a damage card back (%d -> %d)", n, hand(a))
    check(a:getMark("tj351__jiandao_slash") == 1, "剑道: next 杀 forces a discard")
    take(a, "tj351__jiandao")
  end)
end)

H.close(room)

-- 可选：让电脑用 part13 的武将打完整的 4v4 对局，检查不报错、对局能结束。
--   ... test_part13.lua games [局数] [起始种子]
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
H.finish("test_part13")
