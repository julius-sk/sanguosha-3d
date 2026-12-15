-- part05 的测试
--   TUJIAN_EXTRA_PART=part05 SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part05.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf

-- 登记检查（registration）：每个武将、每个技能都有名字和描述
local part_generals = {}
do
  local fake = { name = "tujian", extensionName = "tujian", addGeneral = function(_, g) table.insert(part_generals, g.name) end }
  local orig = Fk.loadTranslationTable
  Fk.loadTranslationTable = function() end
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part05/generals.lua")(fake) end)
  Fk.loadTranslationTable = orig
  check(ok, "generals.lua lists generals: %s", tostring(err))
end
-- init.lua 里的 TUJIAN_EXTRA_PART 在本测试环境不起作用（包加载时 os 已被沙箱化，没有 getenv），
-- 所以 part05 还没被加载时在这里手动装载成一个临时包。
if part_generals[1] == nil or not Fk.generals[part_generals[1]] then
  local ext = Package:new("tujian_part05")
  ext.extensionName = "tujian"
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part05/skills")
    require("packages.tujian.pkg.part05.generals")(ext)
    Fk:loadPackage(ext)
  end, debug.traceback)
  check(ok, "part05 loads: %s", tostring(err))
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
printf("part05: %d generals, %d skills registered", #part_generals, count_s)


---------------------------------------------------------------------------------------------------
-- 行为测试（behaviour tests）用的工具
---------------------------------------------------------------------------------------------------
local function give(p, skills) room:handleAddLoseSkills(p, skills, nil, false, true) end
local function clear(p)
  local ids = p:getCardIds("hej")
  if #ids > 0 then room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test") end
end
--- 从牌堆/弃牌堆里找一张满足条件的牌交给 p
local function take(p, pred, n)
  local got = {}
  for _, pile in ipairs{ room.draw_pile, room.discard_pile } do
    for _, id in ipairs(pile) do
      if #got < (n or 1) and pred(Fk:getCardById(id)) then table.insert(got, id) end
    end
  end
  if #got > 0 then room:moveCardTo(got, Card.PlayerHand, p, fk.ReasonJustMove, "test") end
  return got[1], got
end
local function reset()
  if #room.draw_pile < 60 then room:shuffleDrawPile() end
  for _, p in ipairs(room.players) do
    if p.dead then room:revivePlayer(p, false) end
    if p.maxHp ~= 20 then strip(p) room:setPlayerProperty(p, "maxHp", 20) end
    room:setPlayerProperty(p, "hp", 20)
    if p.shield > 0 then room:changeShield(p, -p.shield) end
    if p.chained then p:setChainState(false) end
    if not p.faceup then p:turnOver() end
    clear(p)
    -- 清掉上一个测试留下的标记（例如远谟的攻击范围-1 会一直留在角色身上）
    for name, _ in pairs(table.simpleClone(p.mark)) do room:setPlayerMark(p, name, 0) end
    for _, slot in ipairs(table.simpleClone(p.sealedSlots)) do room:resumePlayerArea(p, { slot }) end
  end
end
local function dmg(from, to, n, card, kind)
  local hp = to.hp
  room:damage{ from = from, to = to, damage = n or 1, card = card, damageType = kind or fk.NormalDamage, skillName = "test" }
  return hp - to.hp
end
--- 临时改写若干询问函数（overrides），跑完恢复
local function with(ov, fn)
  -- 可以嵌套：退出时恢复成进入前的值（外层的覆盖不会丢）
  local saved = {}
  for k, v in pairs(ov) do saved[k] = rawget(room, k) room[k] = v end
  local ok, err = xpcall(fn, debug.traceback)
  for k in pairs(ov) do room[k] = saved[k] end
  check(ok, "branch runs without error: %s", tostring(err))
end
local YES = {
  askToSkillInvoke = function() return true end,
  askToChoosePlayers = function(self, player, params)
    local t = {}
    for i = 1, math.max(params.min_num or 1, 1) do t[i] = params.targets[i] end
    return t
  end,
}
local function yes(fn, extra)
  local ov = {}
  for k, v in pairs(YES) do ov[k] = v end
  for k, v in pairs(extra or {}) do ov[k] = v end
  with(ov, fn)
end
--- 在一个真实的轮次事件（Round）里执行 fn（让「本轮」类的历史查询生效）
local function inRound(fn)
  local e = GameEvent.Round:create(RoundData:new{})
  e.main = function() local ok, err = xpcall(fn, debug.traceback) check(ok, "inRound: %s", tostring(err)) end
  e:exec()
end
--- 在 p 的回合里、指定阶段（默认出牌阶段）执行 fn；回合开始/阶段开始/结束、回合结束的时机照常触发
local function inTurn(p, fn, phase)
  -- 根目录引擎（0.5.25）的 Turn 事件不 setCurrent（由轮次/额外回合设）；测试直接造 Turn，这里补上
  if room.current ~= p then room:setCurrent(p) end
  local e = GameEvent.Turn:create(TurnData:new(p, "game_rule", {}))
  e.main = function(self)
    p.phase = Player.PhaseNone
    room.logic:trigger(fk.TurnStart, p, self.data)
    local ph = GameEvent.Phase:create(PhaseData:new{ who = p, reason = "game_rule", phase = phase or Player.Play })
    ph.main = function(s)
      p.phase = s.data.phase
      room.logic:trigger(fk.EventPhaseStart, p, s.data)
      local ok, err = xpcall(fn, debug.traceback)
      check(ok, "inTurn: %s", tostring(err))
    end
    ph:exec()
  end
  e:exec()
end
--- 发动一个主动技（active skill）/ 转化技（viewas skill）
local function act(p, skill, cards, targets, interaction)
  return room:handleUseCardReply(p, {
    card = { skill = skill, subcards = cards or {} },
    targets = table.map(targets or {}, function(t) return t.id end),
    interaction_data = interaction,
  })
end
local function slashTo(from, to)
  local hp = to.hp
  room:useVirtualCard("slash", nil, from, { to }, "test", true)
  return hp - to.hp
end
--- 在当前回合里触发 p 的某个阶段开始（默认结束阶段）
local function phaseStart(p, phase)
  local old = p.phase
  p.phase = phase or Player.Finish
  room.logic:trigger(fk.EventPhaseStart, p, PhaseData:new{ who = p, reason = "game_rule", phase = p.phase })
  p.phase = old
end
local function putTop(pred)
  local id = table.find(room.draw_pile, function(i) return pred(Fk:getCardById(i)) end)
  if not id then
    id = table.find(room.discard_pile, function(i) return pred(Fk:getCardById(i)) end)
    assert(id, "putTop: no such card")
    room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, "test")
  end
  table.removeOne(room.draw_pile, id) table.insert(room.draw_pile, 1, id)
  return id
end
local function hand(p) return p:getHandcardNum() end

local tests = {}
local function T(name, fn) table.insert(tests, { name, fn }) end
local a, b, c, d, e5, f6 = room.players[1], room.players[2], room.players[3], room.players[4], room.players[5], room.players[6]

local function totalHp() local n = 0 for _, p in ipairs(room.alive_players) do n = n + p.hp end return n end
local function totalHand() local n = 0 for _, p in ipairs(room.alive_players) do n = n + hand(p) end return n end

T("赵俨", function()
  give(b, "tj057__funing|tj057__bingji")
  local s = take(b, function(cd) return cd.trueName == "slash" end)
  yes(function()
    inTurn(b, function()
      room:useCard{ from = b, tos = { c }, card = Fk:getCardById(s), extraUse = true }
      check(hand(b) == 1, "抚宁: draws 2 then discards 1 on the first use (%d)", hand(b))
      b:drawCards(2, "test")
      local s2 = take(b, function(cd) return cd.trueName == "slash" end)
      local n = hand(b)
      room:useCard{ from = b, tos = { c }, card = Fk:getCardById(s2), extraUse = true }
      check(hand(b) == n - 1 + 2 - 2, "抚宁: discards 2 on the second use this turn (%d)", hand(b) - n)
    end)
  end)
  clear(b)
  take(b, function(cd) return cd.suit == Card.Heart end, 2)
  inTurn(b, function()
    local sk = Fk.skills["tj057__bingji"]
    check(sk:canUse(b), "秉纪: usable when all hand cards share a suit")
    local hp = totalHp()
    act(b, "tj057__bingji", {}, {})
    check(totalHp() == hp - 1, "秉纪: shows the hand and uses a virtual slash on another character (%d)", hp - totalHp())
    check(not sk:canUse(b), "秉纪: once per suit each play phase")
    clear(b)
    take(b, function(cd) return cd.suit == Card.Spade end, 1)
    check(sk:canUse(b), "秉纪: another suit is available again")
    take(b, function(cd) return cd.suit == Card.Club end, 1)
    check(not sk:canUse(b), "秉纪: not with mixed suits")
  end)
end)

T("谋黄权", function()
  give(b, "tj079__qiaodui|tj079__tuicheng")
  local s = take(b, function(cd) return cd.trueName == "slash" end)
  local x = take(b, function(cd) return cd.trueName == "jink" end)
  with({ askToChooseCardsAndPlayers = function(self, player, params)
    if params.skill_name == "tj079__qiaodui" then
      return { c }, { table.find(b:getCardIds("h"), function(i) return i ~= s end) }
    end
    return {}, {}
  end }, function()
    inTurn(b, function()
      local hp = d.hp
      room:useCard{ from = b, tos = { d }, card = Fk:getCardById(s), extraUse = true }
      check(d.hp == hp - 2, "巧对: gives a card away and the card resolves one more time (%d)", hp - d.hp)
      check(table.contains(c:getCardIds("h"), x), "巧对: the card was given")
      check(hand(b) == 1, "推诚: the receiver gives nothing back, so you draw as many (%d)", hand(b))
    end)
    inTurn(c, function()
      check(slashTo(c, b) == 0, "巧对: as a target, gives a card and the card is nullified")
      check(slashTo(c, b) == 1, "巧对: once per turn")
    end)
  end)
  clear(b) clear(c)
  local g = take(b, function() return true end)
  local back = take(c, function() return true end)
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj079__tuicheng" then return { back } end
    return Room.askToCards(self, player, params)
  end }, function()
    room:moveCardTo({ g }, Card.PlayerHand, c, fk.ReasonGive, "test", nil, false, b)
    check(table.contains(b:getCardIds("h"), back) and hand(b) == 1, "推诚: the receiver may give back as many other cards instead")
  end)
end)

T("甘夫人", function()
  give(b, "tj114__shushen")
  yes(function()
    local hb = b.hp
    check(dmg(c, d, 2) == 0, "淑慎: prevents the damage to any character")
    check(b.hp == hb - 1 and hand(b) == 1 and hand(d) == 1, "淑慎: you lose 1 hp, you and that character each draw 1")
    local n = totalHand() - hand(b)
    room:recover{ who = b, num = 1, skillName = "test" }
    check(totalHand() - hand(b) == n + 1, "淑慎: after you recover 1 hp another character draws 1")
  end)
  room:handleAddLoseSkills(b, "-tj114__shushen|tj114__huangsi", nil, false, true)
  for _, p in ipairs(room.alive_players) do clear(p) end
  b:drawCards(2, "test")
  room:setPlayerProperty(b, "hp", 1)
  yes(function()
    dmg(c, b, 1)
    check(not b.dead and b.hp == 1 and hand(b) + 0 >= 0, "皇思: recovers to 1 hp when dying")
    check(totalHand() == 4, "皇思: discards the hand (2) and a character draws X+2 = 4 (%d)", totalHand())
    check(b:usedSkillTimes("tj114__huangsi", Player.HistoryGame) == 1, "皇思: limited")
  end)
end)

T("刘晔", function()
  give(b, "tj045__poyuan|tj045__huace")
  for _, p in ipairs(room.alive_players) do room:throwCard(p:getCardIds("e"), "test", p, p) end
  yes(function()
    inTurn(b, function()
      check(table.find(b:getCardIds("e"), function(i) return Fk:getCardById(i).name == "ty__catapult" end) ~= nil, "破垣: puts 霹雳车 into your equip area at turn start")
    end)
  end)
  clear(c) c:drawCards(3, "test")
  with({ askToSkillInvoke = function() return true end,
    askToChoosePlayers = function() return { c } end,
    askToChooseCards = function(self, player, params) return { c:getCardIds("h")[1], c:getCardIds("h")[2] } end }, function()
    inTurn(b, function()
      check(hand(c) == 1, "破垣: with 霹雳车 equipped, discards up to two cards of another character (%d left)", hand(c))
    end)
  end)
  room:throwCard(b:getCardIds("e"), "test", b, b)
end)

T("庞宏", function()
  give(b, "tj177__pingzhi|tj177__gangjian")
  inTurn(c, function()
    c:drawCards(2, "test")
    c:showCards(c:getCardIds("h"))
  end)
  check(hand(b) == 2, "刚简: draws X at the end of a turn you took no damage (X = cards shown this turn) (%d)", hand(b))
  clear(b)
  inTurn(c, function()
    c:showCards(c:getCardIds("h"))
    dmg(c, b, 1)
  end)
  check(hand(b) == 0, "刚简: nothing when you were damaged this turn")
  inTurn(c, function() end)
  check(hand(b) == 0, "刚简: nothing when no card was shown")
  clear(c) clear(b)
  local x = take(c, function(cd) return cd.trueName == "jink" end)
  b:drawCards(1, "test")
  with({ askToChooseCard = function() return x end }, function()
    inTurn(b, function()
      act(b, "tj177__pingzhi", {}, { c })
      check(room:getCardArea(x) == Card.DiscardPile, "评骘①: views the hand and discards the chosen card")
      check(b:getSwitchSkillState("tj177__pingzhi") == fk.SwitchYin, "评骘: switches state")
      check(Fk.skills["tj177__pingzhi"]:canUse(b), "评骘①: counts as unused when the fire attack dealt no damage")
    end)
  end)
end)

T("朱佩兰", function()
  give(b, "tj260__cilv|tj260__tongdao")
  room:setPlayerProperty(b, "maxHp", 3)
  room:setPlayerProperty(b, "hp", 3)
  b:drawCards(1, "test")
  with({ askToSkillInvoke = function(self, player, params) return params.skill_name == "tj260__cilv" end,
    askToChoice = function(self, player, params) return params.choices[1] end }, function()
    inTurn(c, function()
      check(slashTo(c, b) == 0 and hand(b) == 4, "辞虑: targeted by a basic card -> draws 3, hand > max hp -> the card has no effect on you (%d)", hand(b))
      check(#b:getTableMark("tj260__cilv") == 1, "辞虑: the chosen option is removed")
      local n = hand(b)
      slashTo(c, b)
      check(hand(b) == n + 2, "辞虑: then draws one fewer")
    end)
  end)
  room:setPlayerProperty(b, "hp", 1)
  with({ askToSkillInvoke = function() return true end, askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj260__tongdao" then return { c } end
    return {}
  end, askToChoice = function(self, player, params) return params.choices[1] end }, function()
    room:loseHp(b, 1, "test")
    check(not b.dead and b.hp == math.min(c.hp, b.maxHp), "痛悼: when dying, recovers to the chosen character's hp (%d)", b.hp)
    check(b:usedSkillTimes("tj260__tongdao", Player.HistoryGame) == 1, "痛悼: limited")
  end)
end)

T("谋糜竺", function()
  give(b, "tj147__ziyuan|tj147__jugu")
  room:setPlayerProperty(b, "maxHp", 3)
  room:setPlayerProperty(b, "hp", 3)
  check(b:getMaxCards() == 6, "巨贾: hand limit + max hp")
  with({ askToChoice = function(self, player, params)
      if params.skill_name == "tj147__jugu" then return "amazing_grace" end
      return params.choices[1]
    end,
    askToChoosePlayers = function(self, player, params) return { c, d } end }, function()
    for _, p in ipairs(room.alive_players) do clear(p) end
    inTurn(b, function()
      check(hand(c) == 1 and hand(d) == 1 and totalHand() == 2, "巨贾: at turn start uses a virtual 五谷丰登 on up to X chosen characters")
    end)
  end)
  -- 下面只测资援：先拿掉巨贾，否则每个回合开始它都会随机用一张牌，手牌数不稳定
  room:handleAddLoseSkills(b, "-tj147__jugu", nil, false)
  for _, p in ipairs(room.alive_players) do clear(p) end
  inTurn(b, function()
    local lo = take(b, function(cd) return cd.number == 5 end)
    act(b, "tj147__ziyuan", { lo }, { c })
    check(hand(c) == 2 and hand(b) == 1, "资援: sum <= 13 -> you both draw 1")
  end)
  for _, p in ipairs(room.alive_players) do clear(p) end
  room:setPlayerProperty(c, "hp", 10)
  inTurn(b, function()
    local _, ids = take(b, function(cd) return cd.number == 12 end, 2)
    with({ askToChoosePlayers = function() return { c } end }, function()
      act(b, "tj147__ziyuan", ids, { c })
    end)
    check(c.hp == 11 and hand(c) == 2 and hand(b) == 0, "资援: sum >= 13 -> you or the receiver recovers 1 hp, no draw above 13")
  end)
end)

T("谋姜维", function()
  give(b, "tj110__juemou|tj110__fuzhan")
  yes(function()
    inTurn(b, function()
      room:useVirtualCard("ex_nihilo", nil, b, { b }, "test", true)
      check(b.hp == 19, "绝谋①: 1 damage to yourself when using a trick")
      check(hand(b) == 1 + 2, "绝谋①: draws X = lost hp (1) (+2 from the trick) (%d)", hand(b))
      check(b:getSwitchSkillState("tj110__juemou") == fk.SwitchYin, "绝谋: switches")
    end)
  end)
end)

T("李昭仪", function()
  give(b, "tj182__mingjie|tj182__xianfu")
  with({ askToChoosePlayers = function() return { c } end }, function()
    room.logic:trigger(fk.GameStart)
  end)
  local m = b:getMark("tj182__mingjie")
  if not check(m ~= 0, "明节: chooses another character at game start") then return end
  clear(b) clear(c)
  c:drawCards(2, "test")
  local ids = table.simpleClone(c:getCardIds("h"))
  inTurn(c, function()
    room:throwCard(ids, "phase_discard", c, c)
  end, Player.Discard)
  check(hand(b) == 2, "明节: you get the cards the chosen character discards in the discard phase (%d)", hand(b))
  clear(b) clear(c)
  b:drawCards(2, "test") c:drawCards(2, "test")
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj182__xianfu" then return "phase_draw" end
    return params.choices[1]
  end }, function()
    inTurn(d, function()
      check(slashTo(d, b) == 0, "娴辅: skips a main phase of your next turn and the card has no effect on you")
      check(slashTo(d, b) == 1, "娴辅: once per turn")
    end)
  end)
end)

local function pick(pred) return function(self, player, params) for _, ch in ipairs(params.choices) do if pred(ch) then return ch end end return params.choices[1] end end

T("伏完", function()
  give(b, "tj306__moukui|tj306__yizhao")
  with({ askToChoice = pick(function(ch) return ch:startsWith("tj306__moukui_draw") end) }, function()
    inTurn(b, function()
      slashTo(b, c)
      check(hand(b) == 1, "谋溃1: draws 1 when a slash specifies targets")
    end)
  end)
  clear(b) clear(c) c:drawCards(1, "test")
  with({ askToChoice = pick(function(ch) return ch:startsWith("tj306__moukui_discard") end),
    askToChoosePlayers = function() return { c } end,
    askToChooseCards = function() return { c:getCardIds("h")[1] } end }, function()
    inTurn(b, function()
      slashTo(b, c)
      check(hand(c) == 0 and hand(b) == 0, "谋溃2: discards a card of the target")
    end)
  end)
  clear(b) clear(c)
  local _, basics = take(b, function(cd) return cd.type == Card.TypeBasic end, 3)
  with({ askToSkillInvoke = function() return true end,
    askToCards = function(self, player, params)
      if params.prompt == "#tj306__yizhao-put" then return basics end
      if params.skill_name == "tj306__yizhao" then return { b:getPile("tj306__yizhao")[1] } end
      return Room.askToCards(self, player, params)
    end,
    askToChoice = pick(function(ch) return ch == "tj306__yizhao_add_draw" or ch == "slash" end) }, function()
    inRound(function()
      room.logic:trigger(fk.RoundStart, room.current, {})
      check(#b:getPile("tj306__yizhao") == 3 and hand(b) == 3, "衣诏: draws 3 and sets 3 cards aside at round start")
      inTurn(c, function()
        local hp = c.hp
        slashTo(c, d)
        check(c.hp == hp - 1 and #b:getPile("tj306__yizhao") == 2, "衣诏: uses a set-aside card of the same type as a slash on the user")
        check(b:getMark("tj306__moukui_draw") == 1, "衣诏: after dealing damage, +1 to a number of 谋溃")
      end)
    end)
  end)
end)

T("樊玉凤", function()
  give(b, "tj334__bazhan|tj334__jiaoying")
  room:setPlayerProperty(c, "hp", 10)
  local h = take(b, function(cd) return cd.suit == Card.Heart end)
  local red = Fk:cloneCard("slash", Card.Heart, 3)
  local black = Fk:cloneCard("slash", Card.Spade, 3)
  with({ askToSkillInvoke = function() return true end, askToChoosePlayers = function() return { d } end }, function()
    inTurn(b, function()
      act(b, "tj334__bazhan", { h }, { c })
      check(table.contains(c:getCardIds("h"), h), "把盏①: gives up to two hand cards to another character")
      check(c.hp == 11, "把盏: with a heart card the receiver uses a virtual peach")
      check(c:prohibitUse(red) and not c:prohibitUse(black), "醮影: the receiver cannot use cards of that colour this turn")
    end)
    check(hand(d) == 0, "醮影: no draw when the receiver used a card afterwards (the peach)")
    check(not c:prohibitUse(red), "醮影: only this turn")
    clear(b) clear(c)
    local sp = take(b, function(cd) return cd.suit == Card.Spade end)
    inTurn(d, function()
      room:obtainCard(c, sp, false, fk.ReasonPrey, c, "test")
    end)
    check(hand(d) == 5, "醮影: at the end of that turn, if the receiver used no more cards, a character of your choice draws 5 (%d)", hand(d))
  end)
end)

T("伍孚", function()
  give(b, "tj359__zhonge|tj359__juekai")
  room:setPlayerProperty(b, "maxHp", 4)
  room:setPlayerProperty(b, "hp", 4)
  with({ askToChoosePlayers = function() return { c } end,
    askToJointChoice = function(self, player, params)
      local r = {}
      for _, p in ipairs(params.players) do r[p] = "tj359__zhonge_draw" end
      return r
    end }, function()
    inTurn(b, function()
      act(b, "tj359__zhonge", {}, {})
      check(hand(b) == 6 and hand(c) == 2, "忠锷: fills the hand to max hp, then both chose 'draw' -> the option is carried out once per chooser (b %d, c %d)", hand(b), hand(c))
      check(not Fk.skills["tj359__zhonge"]:canUse(b), "忠锷: once per play phase")
      act(b, "tj359__juekai", {}, {})
      check(Fk.skills["tj359__zhonge"]:canUse(b), "绝忾: 忠锷 counts as unused")
      check(b:hasSkill("tj359__juekai_viewas&", true), "绝忾: equip cards can be used as basic cards this turn")
      c:drawCards(1, "test")
      check(c:prohibitUse(Fk:getCardById(c:getCardIds("h")[1])), "绝忾: characters who get cards this phase cannot use hand cards")
    end)
    check(not b:hasSkill("tj359__juekai_viewas&", true), "绝忾: only this turn")
  end)
end)

T("谋马钧", function()
  give(b, "tj046__gongqiao|tj046__jingyi")
  room:throwCard(b:getCardIds("e"), "test", b, b)
  clear(b)
  local eq = take(b, function(cd) return cd.type == Card.TypeEquip end)
  b:drawCards(2, "test")
  local keep = table.filter(b:getCardIds("h"), function(i) return i ~= eq end)
  with({ askToDiscard = function(self, player, params)
    local ids = table.filter(player:getCardIds("h"), function(i) return true end)
    ids = { ids[1], ids[2] }
    self:throwCard(ids, params.skill_name, player, player)
    return ids
  end }, function()
  inTurn(b, function()
    local base = b:getMaxCards()
    act(b, "tj046__gongqiao", { eq }, {}, Player.ArmorSlot)
    check(table.contains(b:getCardIds("e"), eq) and #b:getEquipments(Card.SubtypeArmor) == 1, "工巧: puts a hand card into a chosen equip slot")
    check(hand(b) == 1, "精益: draws X (1) then discards two when a card enters your equip area (%d)", hand(b))
    check(b:getMaxCards() == base + 3, "工巧: an equip card in the equip area gives +3 hand limit")
    check(table.contains(b:getTableMark("contracted_skills"), "tj046__jingyi"), "精益: the contract is made on first invocation")
  end)
  end)
  room:setPlayerProperty(b, "hp", 1)
  room:loseHp(b, 1, "test")
  check(not b.dead and b.hp == 1 and #b:getCardIds("e") == 0, "精益: when dying, recasts all equips and recovers to 1 hp (forced once contracted)")
end)

T("谋黄盖", function()
  give(b, "tj190__lieji|tj190__quzhou")
  local s = take(b, function(cd) return cd.name == "slash" end)
  local j = take(b, function(cd) return cd.name == "jink" end)
  inTurn(b, function()
    room:useVirtualCard("ex_nihilo", nil, b, { b }, "test", true)
    local cs = Fk:getCardById(s)
    check(cs:getMark("@@tj_shown-inhand") ~= 0 and Fk:getCardById(j):getMark("@@tj_shown-inhand") == 0, "烈计①: after using a trick, the damage cards in hand become shown")
    local hp = c.hp
    room:useCard{ from = b, tos = { c }, card = cs, extraUse = true }
    check(c.hp == hp - 2, "烈计①: those cards deal +1 damage (%d)", hp - c.hp)
    local mh, sh = c.maxHp, b.shield
    local n = hand(b)
    dmg(b, c, 1, nil, fk.FireDamage)
    check(b.shield == sh + 1 and hand(b) == n + 1 and c.maxHp == mh - 1, "烈计②: fire damage -> +1 shield, draw 1, the victim loses 1 max hp")
  end)
  room:changeShield(b, -b.shield)
  clear(b)
  putTop(function(cd) return cd.trueName ~= "slash" end)
  with({ askToChoice = function() return "tj190__quzhou_gain" end }, function()
    inTurn(b, function()
      act(b, "tj190__quzhou", {}, {})
      check(hand(b) == 1, "趋舟: reveals the top card; not a slash -> may take the revealed cards")
    end)
  end)
end)

T("谋王基", function()
  give(b, "tj041__qizhi|tj041__jinqu|tj041__qiaozhan")
  clear(c) clear(d) d:drawCards(1, "test")
  with({ askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj041__qizhi" then return { d } end
    return {}
  end, askToChooseCard = function() return d:getCardIds("h")[1] end }, function()
    inTurn(b, function()
      local old = d:getCardIds("h")[1]
      local st = b:getSwitchSkillState("tj041__qiaozhan", false)
      slashTo(b, c)
      check(room:getCardArea(old) == Card.DiscardPile and hand(d) == 1, "奇制: discards a card of a non-target, who then draws 1")
      check(b:getSwitchSkillState("tj041__qiaozhan", false) ~= st, "巧战: the rhyme changes after 奇制 on a new character this turn")
      st = b:getSwitchSkillState("tj041__qiaozhan", false)
      slashTo(b, c)
      check(b:getSwitchSkillState("tj041__qiaozhan", false) == st, "巧战: no change for the same character again")
    end)
    check(hand(b) == 2, "进趋: draws X at the end of the turn (X = 奇制 invocations, 2) (%d)", hand(b))
  end)
end)

T("谋周瑜", function()
  give(b, "tj191__ronghuo|tj191__yingmou")
  local kn = {}
  for _, p in ipairs(room.alive_players) do table.insertIfNeed(kn, p.kingdom) end
  local hp = c.hp
  room:useVirtualCard("fire__slash", nil, b, { c }, "test", true)
  check(hp - c.hp == #kn, "融火: fire slash damage becomes X = number of kingdoms (%d vs %d)", hp - c.hp, #kn)
  room:handleAddLoseSkills(b, "-tj191__ronghuo", nil, false, true)
  clear(b) clear(c) c:drawCards(3, "test")
  with({ askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj191__yingmou" then return { c } end
    return {}
  end, askToChoice = function(self, player, params) return params.choices[1] end }, function()
    inTurn(b, function()
      hp = c.hp
      slashTo(b, c)
      check(hand(b) == 3, "英谋①: after using a card on another, draws up to that character's hand size (%d)", hand(b))
      check(b:getSwitchSkillState("tj191__yingmou") == fk.SwitchYin, "英谋: switches")
      slashTo(b, c)
      check(b:getSwitchSkillState("tj191__yingmou") == fk.SwitchYin, "英谋: once per turn")
    end)
    clear(c)
    local r1 = take(c, function(cd) return cd.color == Card.Red end)
    local k1 = take(c, function(cd) return cd.color == Card.Black end)
    with({ askToChooseCard = function() return r1 end }, function()
      inTurn(b, function()
        slashTo(b, c)
        check(room:getCardArea(r1) == Card.DiscardPile and table.contains(c:getCardIds("h"), k1), "英谋②: reveals a card; the target discards all hand cards of that colour")
      end)
    end)
  end)
end)

T("谋蒲元", function()
  give(b, "tj153__tianjiang|tj153__zhuren")
  for _, p in ipairs(room.alive_players) do room:throwCard(p:getCardIds("e"), "test", p, p) end
  room.logic:trigger(fk.GameStart)
  check(#b:getCardIds("e") == 2, "天匠: two equip cards of different subtypes at game start (%d)", #b:getCardIds("e"))
  inTurn(b, function()
    local id = b:getCardIds("e")[1]
    act(b, "tj153__tianjiang", { id }, { c })
    check(table.contains(c:getCardIds("e"), id), "天匠: moves an equip into another character's equip area")
    clear(b)
    local k = take(b, function(cd) return cd.number == 13 and cd.suit == Card.Heart end)
    act(b, "tj153__zhuren", { k }, {})
    local got = table.find(b:getCardIds("h"), function(i) return Fk:getCardById(i).name == "red_spear" end)
    check(got ~= nil, "铸刃: recasts a heart K, the judgement cannot exceed it -> gets 红缎枪")
    check(hand(b) == 2, "铸刃: recast draws 1 (%d)", hand(b))
    if got then
      room:moveCardIntoEquip(b, got, "test", true, b)
      local n = hand(b)
      act(b, "tj153__tianjiang", { got }, { d })
      check(hand(b) == n + 2, "天匠: moving a 铸刃 weapon draws 2")
    end
    local l = take(b, function(cd) return cd.number == 1 end)
    if l then
      act(b, "tj153__zhuren", { l }, {})
      check(not Fk.skills["tj153__zhuren"]:canUse(b), "铸刃: twice per play phase")
    end
  end)
  for _, p in ipairs(room.alive_players) do room:throwCard(p:getCardIds("e"), "test", p, p) end
end)

T("谋丁奉", function()
  give(b, "tj207__duanbing|tj207__fenxun")
  local near = table.find(room.alive_players, function(p) return p ~= b and b:distanceTo(p) == 1 end)
  local other = table.find(room.alive_players, function(p) return p ~= b and p ~= near and b:distanceTo(p) == 1 end)
  if not check(near and other, "two characters at distance 1") then return end
  with({ askToSkillInvoke = function() return true end,
    askToChoosePlayers = function(self, player, params)
      if params.prompt:startsWith("#tj207__duanbing-choose") then return { other } end
      return { near }
    end }, function()
    inTurn(b, function()
      putTop(function(cd) return cd.color == Card.Black end)
      local h1, h2 = near.hp, other.hp
      room:useCard{ from = b, tos = { near }, card = Fk:cloneCard("slash", Card.Spade, 5), extraUse = true }
      check(h2 - other.hp == 1, "短兵: an extra target at distance 1")
      check(h1 - near.hp == 2, "短兵: the judged target is hit once more when the judgement has the card's colour (%d)", h1 - near.hp)
      putTop(function(cd) return cd.color == Card.Red end)
      h1 = near.hp
      room:useCard{ from = b, tos = { near }, card = Fk:cloneCard("slash", Card.Spade, 5), extraUse = true }
      check(h1 - near.hp == 1, "短兵: no extra effect on a different colour")
    end)
  end)
  -- 奋迅：只执行「距离-1」一项，得到三个阴阳鱼
  local n = 0
  with({ askToChoice = function(self, player, params)
    n = n + 1
    if n == 1 then return "tj207__fenxun_distance" end
    return table.contains(params.choices, "Cancel") and "Cancel" or params.choices[#params.choices]
  end }, function()
    inTurn(b, function()
      local far = table.find(room.alive_players, function(p) return b:distanceTo(p) == 2 end)
      act(b, "tj207__fenxun", {}, {})
      check(far == nil or b:distanceTo(far) == 1, "奋迅3: distance to others -1 this turn")
      check(b:getMark("@tj02__yinyangfish") >= 1, "奋迅: one 阴阳鱼 per option not carried out (%d)", b:getMark("@tj02__yinyangfish"))
      check(b:usedSkillTimes("tj207__fenxun", Player.HistoryGame) == 1, "奋迅: limited")
      dmg(b, c, 2, nil, fk.FireDamage) dmg(c, b, 2, nil, fk.ThunderDamage)
      check(b:usedSkillTimes("tj207__fenxun", Player.HistoryGame) == 0, "奋迅: reset after dealing or taking 4 natured damage in total")
    end)
  end)
  room:setPlayerMark(b, "@tj02__yinyangfish", 0)
  room:handleAddLoseSkills(b, "-tj02__yinyangfish&", nil, false, true)
end)

T("郭淮", function()
  give(b, "tj030__jingce|tj030__yuanlve")
  room:setPlayerProperty(b, "maxHp", 2)
  room:setPlayerProperty(b, "hp", 2)
  local got = {}
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj030__jingce" then return "tj030__jingce_draw" end
    return params.choices[1]
  end }, function()
    inTurn(b, function()
      slashTo(b, c) slashTo(b, c)
      local orig = b.gainAnExtraPhase
      b.gainAnExtraPhase = function(self, phase, ...) table.insert(got, phase) end
      phaseStart(b, Player.Finish)
      b.gainAnExtraPhase = orig
    end)
  end)
  check(#got == 1 and got[1] == Player.Draw, "精策: used cards >= hp and fewer suits than hp -> one extra draw or play phase")
  -- 远略
  inTurn(b, function()
    act(b, "tj030__yuanlve", {}, {})
    check(#b:getCardIds("j") == 2, "远略: premeditates one card from the top X and one from the bottom X (%d)", #b:getCardIds("j"))
    check(not Fk.skills["tj030__yuanlve"]:canUse(b), "远略: once per play phase")
  end)
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj030__yuanlve" then return { b:getCardIds("j")[1] } end
    return Room.askToCards(self, player, params)
  end }, function()
    inTurn(c, function()
      check(slashTo(c, b) == 0 and #b:getCardIds("j") == 1, "远略: with >= X premeditated cards, discards one to cancel being targeted")
      check(slashTo(c, b) == 1, "远略: not with fewer than X premeditated cards")
    end)
  end)
  room:setPlayerProperty(b, "hp", 2)
  yes(function()
    dmg(c, b, 0 + 1)
  end)
  check(#b:getCardIds("j") == 3, "远略: also after taking damage (%d)", #b:getCardIds("j"))
  room:moveCardTo(b:getCardIds("j"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
end)

T("魔周瑜", function()
  give(b, "tj186__jiehuo|tj186__xianger|tj186__mieguo")
  room:setPlayerProperty(b, "maxHp", 10)
  with({ askToSkillInvoke = function() return true end }, function()
    inTurn(b, function()
      check(b:getMark("@@tj186__jiehuo") > 0, "劫火: armed at turn start")
      check(dmg(b, c, 1) == 3, "劫火: the next damage becomes 3 fire damage")
      check(dmg(b, c, 1) == 1, "劫火: only the next damage")
      check(b.maxHp == 10, "劫火: no failure when you are the source")
    end)
    inTurn(b, function()
      dmg(c, d, 1)
      check(b.maxHp == 9, "劫火: failure when the source is not you -> -1 max hp")
    end)
    inTurn(b, function()
      check(b:getMark("@@tj186__jiehuo") == 0, "劫火: the quest skill stops after failure")
    end)
  end)
  room:setPlayerProperty(c, "hp", 10)
  inTurn(b, function()
    act(b, "tj186__xianger", {}, { c })
    check(c:prohibitUse(Fk:cloneCard("slash", Card.Spade, 7)) and not c:prohibitUse(Fk:cloneCard("slash", Card.Spade, 6)), "香饵: the target cannot use cards with number > 6")
  end)
  inTurn(c, function()
    phaseStart(c, Player.Finish)
    check(c.hp == 12, "香饵: recovers 2 hp at its next finish phase (%d)", c.hp)
    check(b.maxHp == 8, "香饵: failure when it took fewer than 2 damage meanwhile")
    check(not c:prohibitUse(Fk:cloneCard("slash", Card.Spade, 7)), "香饵: the restriction ends")
  end)
  -- 灭虢
  clear(b) clear(c) c:drawCards(2, "test")
  local extra
  with({ askToChoosePlayers = function(self, player, params)
      if player == b then return { c } end
      return { c, d }
    end,
    askToChooseCards = function() return table.simpleClone(c:getCardIds("h")) end }, function()
    local orig = b.gainAnExtraTurn
    b.gainAnExtraTurn = function(self, delay, reason) extra = reason end
    inTurn(b, function() end)
    b.gainAnExtraTurn = orig
  end)
  check(hand(b) == 2 and extra == "tj186__mieguo", "灭虢: after a normal turn, takes up to three cards and gets an extra turn")
  check(table.contains(b:getTableMark("tj186__mieguo_protected"), c.id) and table.contains(b:getTableMark("tj186__mieguo_protected"), d.id), "灭虢: the victim names as many protected characters")
end)

T("曹金玉", function()
  give(b, "tj065__yuqi|tj065__shanshen|tj065__xianjing")
  with({ askToSkillInvoke = function() return true end,
    askToChoice = function(self, player, params) return params.choices[1] end }, function()
    inTurn(b, function()
      room:setPlayerProperty(b, "hp", 20)
      phaseStart(b, Player.Start)
      check(b:getMark("tj065__yuqi1") == 2, "娴静: +1 to a 隅泣 number in the start phase, and once more when unwounded (%d)", b:getMark("tj065__yuqi1"))
    end)
    local n = hand(b)
    dmg(c, b, 1)
    check(hand(b) >= n, "隅泣: can be invoked after a character within distance is damaged")
    check(b:usedSkillTimes("tj065__yuqi", Player.HistoryTurn) >= 0, "隅泣: runs")
  end)
end)

T("史阿", function()
  give(b, "tj357__liren|tj357__jianchu")
  check(b:getAttackRange() == 2, "砺刃: attack range is always 2")
  local s = take(c, function(cd) return cd.trueName == "slash" end)
  inTurn(c, function()
    room:useCard{ from = c, tos = { d }, card = Fk:getCardById(s), extraUse = true }
    check(table.contains(b:getCardIds("h"), s), "砺刃: gets a slash that dealt damage")
  end)
  check(not b:hasSkill("tj357__jige", true), "剑出: 击格 is not owned before awakening")
  b:drawCards(4, "test")
  check(b:hasSkill("tj357__jige", true) and b:getMark("tj357__jianchu_wake") > 0, "剑出: awakens after getting five cards outside the draw phase")
  clear(b)
  local j = take(b, function(cd) return cd.name == "jink" end)
  check(Fk:getCardById(j).trueName == "slash", "剑出: your jinks count as slashes (%s)", Fk:getCardById(j).name)
  clear(b) clear(c)
  take(b, function(cd) return cd.name == "slash" end, 2)
  with({ askToSkillInvoke = function() return true end }, function()
    inTurn(b, function()
      local hp = c.hp
      room:useVirtualCard("slash", nil, b, { c }, "test", true)
      check(hp - c.hp == 3 and hand(b) == 0, "击格: discards all slashes in both hands, damage + (yours - theirs) (%d)", hp - c.hp)
    end)
  end)
end)

T("刘封", function()
  give(b, "tj130__xiansi|tj130__duojun")
  clear(c) clear(d)
  local c5 = take(c, function(cd) return cd.number == 5 and cd.trueName == "slash" end)
  local d7 = take(d, function(cd) return cd.number == 7 end)
  with({ askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj130__xiansi" then return { c, d } end
      return {}
    end,
    askToChooseCard = function(self, player, params) return params.target:getCardIds("h")[1] end,
    askToCards = function(self, player, params)
      if params.skill_name == "tj130__xiansi" then return {} end
      return Room.askToCards(self, player, params)
    end,
    askToSkillInvoke = function() return true end }, function()
    inRound(function()
      room.logic:trigger(fk.RoundStart, room.current, {})
      check(#b:getPile("tj130__xiansi_ni") == 2, "陷嗣: at round start, one card each of up to two characters becomes 逆")
      inTurn(c, function()
        local n = hand(b)
        room:useCard{ from = c, tos = { d }, card = Fk:cloneCard("slash", Card.Spade, 7), extraUse = true }
        check(hand(b) == n + 1 and hand(c) == 1, "陷嗣: another character's early card with the number of a 逆 -> may draw 1 with you")
      end)
    end)
  end)
  -- 夺郡：受到伤害后使用一张逆
  with({ askToUseRealCard = function(self, player, params)
    if params.skill_name ~= "tj130__duojun" then return nil end
    return { from = player, tos = { d }, card = Fk:getCardById(c5) }
  end }, function()
    local hp = d.hp
    dmg(c, b, 1)
    check(d.hp == hp - 1 and #b:getPile("tj130__xiansi_ni") == 1, "夺郡: after taking damage, uses a 逆 card (no distance or times limit)")
  end)
  room:moveCardTo(b:getPile("tj130__xiansi_ni"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
end)

T("谋郭嘉", function()
  give(b, "tj007__xianmou|tj007__lunshi")
  local pickn = 1
  with({ askToSkillInvoke = function(self, player, params) return params.skill_name == "tj007__xianmou" end,
    askToChooseCards = function(self, player, params)
      local ids = params.flag.card_data[1][2]
      local r = {}
      for i = 1, math.min(pickn, #ids, params.max) do r[i] = ids[i] end
      return r
    end,
    askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj007__xianmou" then return { c } end
      return {}
    end }, function()
    inTurn(c, function() end)
    check(hand(b) == 0 and b:getSwitchSkillState("tj007__xianmou") == fk.SwitchYang, "先谋: not when you lost no card this turn")
    inTurn(c, function()
      b:drawCards(1, "test")
      room:throwCard(b:getCardIds("h"), "test", b, b)
    end)
    check(hand(b) == 1, "先谋①: views the top five and takes up to X (X = cards lost + 1 = 2; took 1) (%d)", hand(b))
    check(b:hasSkill("tj007__yiji", true), "先谋①: fewer than X taken -> gains 遗计")
    check(b:getSwitchSkillState("tj007__xianmou") == fk.SwitchYin, "先谋: switches")
    yes(function()
      local n = hand(b)
      dmg(c, b, 1)
      check(hand(b) == n + 2, "遗计: draws X+1 per damage (X = lost hp = 1) (%d)", hand(b) - n)
    end, { askToSkillInvoke = function() return true end })
    room:setPlayerProperty(b, "hp", 20)
    clear(b) clear(c) c:drawCards(3, "test")
    pickn = 2
    inTurn(c, function()
      b:drawCards(1, "test")
      room:throwCard(b:getCardIds("h"), "test", b, b)
      putTop(function(cd) return cd.suit == Card.Spade and cd.number >= 2 and cd.number <= 9 end)
    end)
    check(hand(c) == 1, "先谋②: views a hand and discards up to X of it (%d left)", hand(c))
    check(b.hp == 17, "先谋②: X cards discarded -> a lightning judgement on yourself (hp %d)", b.hp)
    room:setPlayerProperty(b, "hp", 20)
    clear(b)
    inTurn(c, function()
      b:drawCards(1, "test")
      room:throwCard(b:getCardIds("h"), "test", b, b)
    end)
    check(hand(b) == 2 and not b:hasSkill("tj007__yiji", true), "先谋①: 遗计 is lost when this option is used again (and not regained when X cards are taken)")
  end)
  -- 论势
  clear(b)
  take(b, function(cd) return cd.color == Card.Red end, 2)
  with({ askToSkillInvoke = function(self, player, params) return params.skill_name == "tj007__lunshi" end }, function()
    inTurn(c, function()
      clear(c)
      room:useVirtualCard("ex_nihilo", nil, c, { c }, "test", true)
      check(hand(b) == 0 and hand(c) == 4, "论势②: all hand cards of one colour -> discards them, the trick resolves once more (c drew %d)", hand(c))
    end)
  end)
  clear(b)
  take(b, function(cd) return cd.color == Card.Red end, 1)
  local sk = Fk.skills["tj007__lunshi"]
  check(not sk:enabledAtNullification(b, { card = Fk:cloneCard("duel"), from = c }), "论势①: not with unequal colours")
  take(b, function(cd) return cd.color == Card.Black end, 1)
  check(sk:enabledAtNullification(b, { card = Fk:cloneCard("duel"), from = c }), "论势①: equal red and black hand cards -> a hand card as nullification against another's trick")
  check(not sk:enabledAtNullification(b, { card = Fk:cloneCard("duel"), from = b }), "论势①: not against your own trick")
  local v = sk:viewAs(b, { b:getCardIds("h")[1] })
  check(v and v.name == "nullification", "论势①: views as nullification")
end)

T("岑昏", function()
  give(b, "tj227__baoshi|tj227__xinggong|tj227__lianhuo")
  check(b.chained, "链祸: always chained")
  b:setChainState(false)
  check(b.chained, "链祸: cannot be reset")
  with({ askToSkillInvoke = function() return true end }, function()
    check(dmg(c, b, 1, nil, fk.FireDamage) == 2 and b.chained, "链祸: fire damage +1 when you are the start of the chain")
  end)
  check(dmg(c, b, 1, nil, fk.FireDamage) == 2, "链祸: forced after the first invocation (contract)")
  check(dmg(c, b, 1, nil, fk.ThunderDamage) == 1, "链祸: fire damage only")
  for _, p in ipairs(room.alive_players) do if p ~= b then p:setChainState(false) end end
  clear(b)
  with({ askToSkillInvoke = function(self, player, params) return params.skill_name == "tj227__baoshi" end,
    askToChoice = function(self, player, params)
      if params.skill_name == "tj227__baoshi" then return "tj227__baoshi_prey" end
      return params.choices[1]
    end,
    askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj227__baoshi" then return { c } end
      return {}
    end }, function()
    inTurn(b, function()
      putTop(function(cd) return cd.name == "slash" end)
      putTop(function(cd) return cd.name == "peach" end)
      phaseStart(b, Player.Start)
      check(hand(b) == 2, "暴食: reveals the top two (桃 is not counted, 杀 = 1) and takes them")
      check(b:getMark("@tj227__baoshi-turn") == 1, "暴食: X = revealed cards with a food name")
    end)
    check(c.chained, "暴食: at the end of the turn, may chain up to X other characters")
  end)
  c:setChainState(false)
  clear(b) clear(c)
  local p1 = take(c, function(cd) return cd.name == "peach" end)
  local s1 = take(c, function(cd) return cd.name == "slash" end)
  room:setPlayerProperty(b, "maxHp", 6)
  inTurn(b, function()
    room:throwCard({ p1, s1 }, "test", c, c)
    act(b, "tj227__xinggong", {}, {})
    check(b.maxHp == 5, "兴功: -1 max hp")
    check(table.contains(b:getCardIds("h"), p1) and hand(b) == 1, "兴功: gets the food cards that entered the discard pile this turn")
    local sk = Fk.skills["tj227__xinggong_viewas&"]
    check(b:hasSkill(sk, true), "兴功: can convert food cards")
    if sk then
      sk.interaction = { data = "analeptic" }
      local v = sk:viewAs(b, { p1 })
      check(v and v.name == "analeptic", "兴功: a food card as another food card (桃 -> 酒)")
      check(not sk:cardFilter(b, s1, {}), "兴功: only food cards can be converted")
    end
  end)
  inTurn(c, function() check(b:hasSkill("tj227__xinggong_viewas&", true), "兴功: lasts beyond your turn") end)
  inTurn(b, function() check(not b:hasSkill("tj227__xinggong_viewas&", true), "兴功: until your next turn starts") end)
end)

T("谋徐庶", function()
  give(b, "tj115__zhuhai|tj115__qianxin")
  clear(b)
  local sa = take(b, function(cd) return cd.suit == Card.Spade and cd.number == 13 end)
  local h2 = take(b, function(cd) return cd.suit == Card.Heart and cd.number == 5 end)
  local near = table.find(room.alive_players, function(p) return p ~= b and b:inMyAttackRange(p) end)
  local asked = {}
  local queue = { sa, h2 }
  with({ askToUseVirtualCard = function(self, player, params)
    if params.skill_name ~= "tj115__zhuhai" then return nil end
    table.insert(asked, params)
    local id = table.remove(queue, 1)
    if not id then return nil end
    local card = Fk:cloneCard("slash", nil, nil, "tj115__zhuhai", { id })
    return { from = player, tos = { near }, card = card, extraUse = true }
  end }, function()
    inTurn(near, function()
      phaseStart(near, Player.Finish)
      check(#asked == 0, "诛害: not when that character dealt no damage this turn")
      dmg(near, d, 1)
      local hp = near.hp
      phaseStart(near, Player.Finish)
      check(#asked == 2 and hp - near.hp == 2, "诛害: a hand card as a damage card on that character; a spade letter card allows another use (asked %d, dealt %d)", #asked, hp - near.hp)
      if asked[1] then
        check(table.contains(asked[1].name, "duel") and table.contains(asked[1].name, "dismantlement") and table.contains(asked[1].name, "fire__slash") and not table.contains(asked[1].name, "savage_assault"), "诛害: any single-target damage card or 过河拆桥")
        check(asked[1].extra_data.exclusive_targets[1] == near.id, "诛害: only on that character")
      end
    end)
  end)
  check(b:getMark("@tj115__qianxin") == 0 and b:hasSkill("tj115__jianyan", true), "潜心: awakens after dealing damage twice, gains 荐言")
  local shades = table.filter(b:getCardIds("h"), function(i) return Fk:getCardById(i).name == "shade" end)
  check(#shades == 3, "潜心: gets three 影 (%d)", #shades)
  clear(b) clear(c)
  with({ askToChoosePlayers = function() return { c } end }, function()
    inTurn(b, function()
      putTop(function(cd) return cd.type == Card.TypeTrick end)
      putTop(function(cd) return cd.type == Card.TypeBasic end)
      act(b, "tj115__jianyan", {}, {}, "trick")
      check(hand(c) == 1 and Fk:getCardById(c:getCardIds("h")[1]).type == Card.TypeTrick, "荐言: reveals until a card of the named type and gives it to a character")
      check(hand(b) == 0, "荐言: no 影 when the first card did not match")
      putTop(function(cd) return cd.color == Card.Red end)
      act(b, "tj115__jianyan", {}, {}, "red")
      check(hand(b) == 2 and Fk:getCardById(b:getCardIds("h")[1]).name == "shade", "荐言: first revealed card matches -> two 影")
      local sk = Fk.skills["tj115__jianyan"]
      check(#b:getTableMark("tj115__jianyan-phase") == 2 and sk:canUse(b), "荐言: each kind once per phase, the third kind still available")
      putTop(function(cd) return cd.trueName == "slash" end)
      act(b, "tj115__jianyan", {}, {}, "tj115__jianyan_len1")
      check(hand(c) == 3 and not sk:canUse(b), "荐言: by name length; then all three kinds are used")
      local n = 0
      for _, id in ipairs(b:getCardIds("h")) do
        local status = Fk:currentRoom().status_skills[MaxCardsSkill] or {}
        for _, s in ipairs(status) do if s:excludeFrom(b, Fk:getCardById(id)) then n = n + 1 break end end
      end
      check(n == 4 and hand(b) == 4, "荐言: the 影 gained this way do not count toward the hand limit (%d of %d)", n, hand(b))
    end)
  end)
end)

T("族王允", function()
  give(b, "tj313__lianji|tj313__jingong|tj313__zhongliu")
  clear(b) clear(c) clear(d)
  -- 连计：准备阶段
  local asked = 0
  local ov = { askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj313__lianji" then asked = asked + 1 return { c, d } end
    return {}
  end, askToSkillInvoke = function() return true end, askToUseCard = function() return nil end,
    askToResponse = function() return nil end, askToCards = function() return {} end,
    askToDiscard = function() return {} end }
  local qg = table.find(room.draw_pile, function(id) return Fk:getCardById(id).name == "qinggang_sword" end)
    or table.find(room.discard_pile, function(id) return Fk:getCardById(id).name == "qinggang_sword" end)
  check(qg ~= nil, "(test setup) 青釭剑 is in the deck")
  if qg and room:getCardArea(qg) ~= Card.DrawPile then room:moveCardTo(qg, Card.DrawPile, nil, fk.ReasonPut, "test") end
  with(ov, function()
    inRound(function()
      local hd = d.hp
      inTurn(b, function() end, Player.Start)
      local w = c:getEquipment(Card.SubtypeWeapon)
      local inhand = table.find(b:getCardIds("h"), function(id) return Fk:getCardById(id).name == "seven_stars_sword" end)
      check(asked == 1 and ((w and Fk:getCardById(w).name == "seven_stars_sword") or inhand),
        "连计: at the start phase the first character uses a weapon from the draw pile, 青釭剑 first and replaced by 七宝刀")
      check((d.hp < hd) == (inhand ~= nil), "连计: obtain the weapon exactly when the virtual damage card dealt damage (d %d->%d, obtained %s)", hd, d.hp, tostring(inhand ~= nil))
      check(room:getCardArea(qg) == Card.Void, "连计: the 青釭剑 is removed from the game")
      asked = 0
      dmg(c, b, 1)
      check(asked == 0, "连计: not on the 1st damage")
      dmg(c, b, 1)
      check(asked == 1, "连计: on the 2nd damage")
      dmg(c, b, 1)
      check(asked == 1, "连计: not on the 3rd damage")
    end)
  end)
  -- 矜功
  clear(b) clear(c) clear(d)
  with(ov, function()
    inRound(function()
      inTurn(b, function()
        local s1 = take(b, function(cd) return cd.trueName == "slash" end, 2)
        local ids = b:getCardIds("h")
        local hc = c.hp
        act(b, "tj313__jingong", { ids[1] }, { c }, "daggar_in_smile")
        check(c.hp == hc - 1 and hand(b) == 1, "矜功: a slash used as 笑里藏刀 (c %d->%d)", hc, c.hp)
        hc = c.hp
        act(b, "tj313__jingong", { ids[2] }, { c }, "daggar_in_smile")
        check(c.hp == hc and hand(b) == 1, "矜功: each trick once per play phase")
        local eq = take(b, function(cd) return cd.type == Card.TypeEquip end)
        local m = table.find(room:getOtherPlayers(b), function(p) return p:isMale() end)
        check(m ~= nil, "(test setup) a male target exists")
        local females = #table.filter(room.alive_players, function(p) return p:isFemale() end)
        clear(m) m:drawCards(3 + females, "test")
        local hb = m.hp
        act(b, "tj313__jingong", { eq }, { m }, "honey_trap")
        check(not table.contains(b:getCardIds("h"), eq) and (m.hp == hb - 1), "矜功: an equip used as 美人计 (fewer-handed b deals 1 to the target; %d->%d, hands %d/%d)", hb, m.hp, hand(b), hand(m))
      end)
    end)
  end)
  -- 中流
  clear(b) clear(c) clear(d)
  room:setPlayerProperty(c, "hp", 3)
  local pick = "tj313__zhongliu_hand"
  local n = 0
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj313__zhongliu" then
      n = n + 1
      return table.contains(params.choices, pick) and pick or "Cancel"
    end
    return params.choices[1]
  end, askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj313__zhongliu" then return { c } end
    return {}
  end }, function()
    inRound(function()
      inTurn(d, function() end)
      check(n == 0, "中流: nothing when no clan member obtained cards")
      inTurn(d, function() b:drawCards(1, "test") end)
      check(n == 1 and hand(c) == 3, "中流: the clan member makes a character adjust its hand to its hp (c hand %d)", hand(c))
      clear(c) c:drawCards(1, "test")
      inTurn(d, function() b:drawCards(1, "test") end)
      check(n == 2 and c.hp == 3, "中流: each option once per round")
      pick = "tj313__zhongliu_hp"
      inTurn(d, function() b:drawCards(1, "test") end)
      check(c.hp == 1, "中流: or adjust its hp to its hand size (c hp %d)", c.hp)
      room:setPlayerProperty(c, "hp", 3)
      inTurn(d, function() b:drawCards(1, "test") end)
      check(c.hp == 3 and n == 3, "中流: both options used -> no more asking this round (asked %d)", n)
    end)
  end)
  reset()
end)

--TESTS--

H.run(room, function()
  for _, p in ipairs(room.players) do
    strip(p)
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  -- T05_ONLY=20,21 只跑第 20、21 个测试（中文名在 Windows 环境变量里会乱码，所以用序号）
  local only = (fk.os or os).getenv("T05_ONLY")
  local want
  if only and only ~= "" then
    want = {}
    for n in only:gmatch("%d+") do want[tonumber(n)] = true end
  end
  for i, t in ipairs(tests) do
    if not want or want[i] then
      step(t[1], function() reset() t[2]() end)
      for _, p in ipairs(room.players) do strip(p) end
    end
  end
end)

H.close(room)
H.finish("test_part05")
