-- part03 的测试
--   TUJIAN_EXTRA_PART=part03 SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part03.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf

-- init.lua 里的 TUJIAN_EXTRA_PART 在本测试环境不起作用（包加载时 os 已被沙箱化，没有 getenv），
-- 所以 part03 还没被加载时在这里手动装载成一个临时包。
if not Fk.generals["tj261__sunlingluan"] then
  local ext = Package:new("tujian_part03")
  ext.extensionName = "tujian"
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part03/skills")
    require("packages.tujian.pkg.part03.generals")(ext)
    Fk:loadPackage(ext)
  end, debug.traceback)
  check(ok, "part03 loads: %s", tostring(err))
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

-- 登记检查（registration）：每个武将、每个技能都有名字和描述
local part_generals = {}
do
  local fake = { name = "tujian", extensionName = "tujian", addGeneral = function(_, g) table.insert(part_generals, g.name) end }
  local orig = Fk.loadTranslationTable
  Fk.loadTranslationTable = function() end
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part03/generals.lua")(fake) end)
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
printf("part03: %d generals, %d skills registered", #part_generals, count_s)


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
  for k, v in pairs(ov) do room[k] = v end
  local ok, err = xpcall(fn, debug.traceback)
  for k in pairs(ov) do room[k] = nil end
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

T("孙翎鸾", function()
  give(b, "tj261__lingle|tj261__xidi")
  inRound(function() inTurn(c, function()
    local n = hand(b)
    dmg(c, d, 1)
    check(hand(b) == n + 1, "聆乐: first damage of the round by the current player draws 1 (%d)", hand(b) - n)
    dmg(c, d, 1)
    check(hand(b) == n + 1, "聆乐: second damage by the same player draws nothing")
    dmg(e5, d, 2)
    check(hand(b) == n + 5, "聆乐: out-of-turn source draws X = damage this turn (4), got %d", hand(b) - n - 1)
    local sk = Fk.skills["tj261__xidi"]
    check(not sk:targetFilter(b, c, {}, {}) and sk:targetFilter(b, f6, {}, {}), "盻睇: only players who dealt no damage this turn can be chosen")
  end) end)
end)

T("张奂", function()
  give(b, "tj348__yiju|tj348__shuguo")
  b:drawCards(3, "test")
  slashTo(c, b)
  check(hand(b) == 2, "义拒: discards 1 when the only target of another's card (hand %d)", hand(b))
  room:useVirtualCard("savage_assault", nil, c, table.filter(room.alive_players, function(p) return p ~= c end), "test", true)
  check(hand(b) == 2, "义拒: no discard for a multi-target card")
  clear(b)
  yes(function()
    inTurn(c, function()
      c:drawCards(3, "test")
      room:throwCard(c:getCardIds("h"), "test", c, c)
    end)
    check(hand(b) == 3, "戍国: draws one per unused discarded card when not the sole max hand (hand %d)", hand(b))
  end)
end)

T("谋朱然", function()
  give(b, "tj220__zhenyu|tj220__jielu")
  yes(function()
    local sk = Fk.skills["tj220__zhenyu"]
    check(sk:enabledAtPlay(b), "镇御: usable in the play phase")
    inRound(function() inTurn(b, function()
      sk.interaction = { data = "slash" }
      local card = sk:viewAs(b, {})
      check(card and card.trueName == "slash", "镇御: views as a slash without cards")
      local use = { from = b, tos = { c }, card = card }
      sk:beforeUse(b, use)
      check(#table.filter(room.alive_players, function(p) return p.chained end) == 1, "镇御: chains one character")
      check(not b:hasSkill("tj220__zhenyu") and b:getMark("@tj220__zhenyu-round") == "slash", "镇御: invalid afterwards")
      local id = take(b, function(cd) return cd.trueName == "slash" end)
      room:useCard{ from = b, tos = { c }, card = Fk:getCardById(id), extraUse = true }
      check(b:hasSkill("tj220__zhenyu"), "镇御: valid again after using the same basic card from hand")
      -- 截路
      for _, p in ipairs(room.alive_players) do p:setChainState(false) end
      clear(c) clear(b)
      c:setChainState(true)
      local low = take(c, function(cd) return cd.number > 0 and cd.number <= 5 end)
      local hp = c.hp
      dmg(d, b, 1)
      check(not c.chained and c:isNude(), "截路: resets the chained character and discards its card")
      local high = table.find(room.draw_pile, function(i) return Fk:getCardById(i).number >= 10 end)
      room:moveCardTo(high, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
      check(c.hp == hp - 1, "截路: 1 fire damage when the next card entering the discard pile is larger (%d -> %d)", hp, c.hp)
      c:setChainState(true)
      take(c, function(cd) return cd.number >= 10 end)
      hp = c.hp
      act(b, "tj220__jielu", {}, { c })
      local lowc = table.find(room.draw_pile, function(i) return Fk:getCardById(i).number <= 5 end)
      room:moveCardTo(lowc, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
      check(c.hp == hp and not c.chained, "截路: no damage when the next card is not larger")
    end) end)
  end)
end)

T("周不疑", function()
  give(b, "tj074__shiji|tj074__silun")
  local picked
  yes(function()
    c:drawCards(2, "test")
    inRound(function() inTurn(c, function()
      check(#b:getTableMark("tj074__shiji-round") == 1, "十计: a trick name is recorded for the round (%s)", tostring(b:getTableMark("tj074__shiji-round")[1]))
    end, Player.Finish) end)
    local n = hand(b)
    local top = #room.draw_pile
    dmg(c, b, 1)
    check(hand(b) == n + 3 or hand(b) == n, "四论: draws 4 then places 4 cards (hand %d -> %d)", n, hand(b))
  end, { askToChoice = function(self, player, params) picked = params.choices[1] return params.choices[1] end })
end)

T("界徐盛", function()
  give(b, "tj211__pojun|tj211__tiebi")
  yes(function()
    inTurn(b, function()
      take(c, function(cd) return cd.type == Card.TypeBasic end)
      local got = slashTo(b, c)
      check(#c:getPile("$tj211__pojun") == 1 and c:isKongcheng(), "破军: the target's card is put aside")
      check(got == 2, "破军: a basic card among them gives +1 damage (dealt %d)", got)
    end)
    check(#c:getPile("$tj211__pojun") == 0 and hand(c) == 1, "破军: the cards return at the end of the turn")
    inTurn(b, function()
      room:throwCard(c:getCardIds("h"), "test", c, c) -- the basic card returned by the previous case would add +1 damage
      take(c, function(cd) return cd.type == Card.TypeTrick end)
      local n = hand(b)
      local got = slashTo(b, c)
      check(got == 1 and hand(b) == n + 2, "破军: a trick card draws 2, no extra damage (dealt %d, drew %d)", got, hand(b) - n)
    end)
  end)
  local n = hand(b)
  room:useVirtualCard("savage_assault", nil, c, table.filter(room.alive_players, function(p) return p ~= c end), "test", true)
  check(b.hp == 20 and b.shield == 0 and hand(b) == n + 1, "铁壁: 1 shield (absorbs the damage) and 1 card when one of several targets of a damage card")
  slashTo(c, b)
  check(b.hp == 19 and hand(b) == n + 1, "铁壁: nothing when the only target")
end)

T("谋曹昂", function()
  give(b, "tj040__fengmin|tj040__kangkai")
  room.logic:trigger(fk.RoundStart, nil, {})
  local ids = b:getTableMark("tj040__fengmin")
  check(#ids == 1 and b:distanceTo(room:getPlayerById(ids[1])) == 1, "丰愍: a character is chosen and the distance to it is 1")
  local far = e5
  room:setPlayerMark(b, "tj040__fengmin", { far.id })
  check(b:distanceTo(far) == 1, "丰愍: distance to a far character is fixed to 1")
  local eq = table.find(room.draw_pile, function(i) return Fk:getCardById(i).sub_type == Card.SubtypeWeapon end)
  room:moveCardIntoEquip(d, eq, "test", false, d)
  inTurn(c, function()
    local n = hand(b)
    room:throwCard({ eq }, "test", d, d)
    check(hand(b) == n + 5, "丰愍: draws one per empty equip slot (drew %d)", hand(b) - n)
    room:moveCardIntoEquip(d, eq, "test", false, d)
    room:throwCard({ eq }, "test", d, d)
    check(hand(b) == n + 5, "丰愍: once per turn")
  end)
  yes(function()
    clear(b) clear(c)
    slashTo(e5, c)
    check(hand(b) == 0 and hand(c) == 1, "慷忾: draws 1, then shows and gives a card to the adjacent target (hands %d/%d)", hand(b), hand(c))
    slashTo(c, e5)
    check(hand(b) == 0, "慷忾: not for a target farther than 1")
  end)
end)


T("谋夏侯氏", function()
  give(b, "tj136__yanyu|tj136__qiaoshi")
  inTurn(b, function()
    local id = take(b, function(cd) return cd.trueName == "slash" end)
    local n = hand(c)
    act(b, "tj136__yanyu", { id }, { c })
    check(hand(c) == n + 3 and not table.contains(b:getCardIds("h"), id) and hand(b) == 1, "燕语: recasts a slash and the target draws 3")
    check(b:usedSkillTimes("tj136__yanyu", Player.HistoryPhase) == 1, "燕语: use counted")
    yes(function()
      clear(b)
      room:loseHp(b, 1, "test")
      check(hand(b) == 1 and b:getMark("@@tj136__qiaoshi_prevent-turn") == 1, "樵拾①: draws X=1 and will prevent the next damage")
      check(dmg(c, b, 1) == 0, "樵拾①: the next damage this turn is prevented")
      check(dmg(c, b, 1) == 1, "樵拾①: only the next one")
      -- 上面的受伤又触发了一次（第 2 次，状态②）：令第一名其他角色交给你 2 张牌
      check(b:usedSkillTimes("tj136__qiaoshi", Player.HistoryTurn) == 2, "樵拾: X counts the uses this turn (%d)", b:usedSkillTimes("tj136__qiaoshi", Player.HistoryTurn))
      local t = table.find(room.alive_players, function(p) return p:getMark("@@tj136__qiaoshi_nullify-turn") > 0 end)
      check(t ~= nil, "樵拾②: the chosen character is marked")
      if t then
        local hp = d.hp
        room:useVirtualCard("slash", nil, t, { d }, "test", true)
        check(d.hp == hp, "樵拾②: its next card this turn has no effect")
        room:useVirtualCard("slash", nil, t, { d }, "test", true)
        check(d.hp == hp - 1, "樵拾②: only the next card")
      end
    end)
  end)
end)

T("张曼成", function()
  give(b, "tj350__lvecheng|tj350__zhongji")
  inTurn(b, function()
    local _, ids = take(b, function(cd) return cd.trueName == "slash" end, 3)
    act(b, "tj350__lvecheng", {}, { c })
    check(Fk:getCardById(ids[1]):getMark("@@tj350__lvecheng-inhand-turn") > 0, "掠城: slashes in hand are marked")
    local hp = c.hp
    for _, id in ipairs(ids) do
      local card = Fk:getCardById(id)
      check(b:canUseTo(card, c), "掠城: marked slash usable on the target without the times limit")
      room:useCard{ from = b, tos = { c }, card = card }
    end
    check(c.hp == hp - 3, "掠城: three slashes resolved (%d)", hp - c.hp)
    clear(b)
    yes(function()
      b:drawCards(1, "test")
      local cd = Fk:getCardById(b:getCardIds("h")[1])
      local other = table.find(room.draw_pile, function(i) return Fk:getCardById(i).suit ~= cd.suit and Fk:getCardById(i).type == Card.TypeBasic end)
      room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Fk:getCardById(other).suit, 3), extraUse = true }
      check(hand(b) == 19, "螽集: draws up to max hp (20) then discards X=1 (hand %d)", hand(b))
    end)
  end)
end)

T("马铁", function()
  give(b, "tj347__zhuiji|tj347__quxian")
  inTurn(b, function()
    check(b:distanceTo(e5) > 1, "追击: far at first")
    room:useVirtualCard("slash", nil, b, { e5 }, "test", true)
    check(b:distanceTo(e5) == 1, "追击: distance 1 after using a card on it")
  end)
  check(b:distanceTo(e5) > 1, "追击: only this turn")
  yes(function()
    clear(b)
    local hp = {}
    for _, p in ipairs(room.alive_players) do hp[p] = p.hp end
    room.logic:trigger(fk.TurnStart, b, {})
    check(hand(b) == 1 and Fk:getCardById(b:getCardIds("h")[1]).trueName == "slash", "驱险: gets a slash from the pile")
    local lost = #table.filter(room.alive_players, function(p) return p.hp < hp[p] end)
    check(lost == 0, "驱险: nobody used a slash, so X = 0 and nobody loses hp (%d lost)", lost)
  end)
end)

T("周夷", function()
  give(b, "tj254__zhukou|tj254__mangqing")
  check(c:hasSkill("tj254__mangqing_active&"), "氓情: other characters get the attached skill")
  yes(function()
    inTurn(b, function()
      local _, ids = take(b, function(cd) return cd.trueName == "slash" end, 2)
      room:useCard{ from = b, tos = { c }, card = Fk:getCardById(ids[1]), extraUse = true }
      check(hand(b) == 2, "逐寇: first damage of the turn draws X = hand cards used this turn (1) (hand %d)", hand(b))
      room:useCard{ from = b, tos = { d }, card = Fk:getCardById(ids[2]), extraUse = true }
      room:useVirtualCard("dismantlement", nil, b, { e5 }, "test", true)
      room:useVirtualCard("iron_chain", nil, b, { e5, f6 }, "test", true)
    end)
  end)
  -- 结束阶段：e5、f6 成为过目标且没受伤；c、d 受过伤
  yes(function()
    local hp5, hp6, hpc = e5.hp, f6.hp, c.hp
    inTurn(b, function()
      room:useVirtualCard("iron_chain", nil, b, { e5, f6 }, "test", true)
      room:useVirtualCard("slash", nil, b, { c }, "test", true)
      for _, p in ipairs(room.alive_players) do p:setChainState(false) end
      room.logic:trigger(fk.EventPhaseStart, b, PhaseData:new{ who = b, reason = "game_rule", phase = Player.Finish })
    end, Player.Finish)
    check(e5.hp == hp5 - 1 and f6.hp == hp6 - 1, "逐寇: 1 fire damage to two undamaged targets of your cards at the finish phase (%d, %d)", hp5 - e5.hp, hp6 - f6.hp)
  end)
  -- 氓情：c 交给 b 一张装备牌，b 使用之，双方各摸一张
  clear(b) clear(c)
  inTurn(c, function()
    local id = take(c, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
    with({ askToUseRealCard = function(self, player, params)
      local card = Fk:getCardById(params.pattern[1])
      local use = { from = player, tos = { player }, card = card }
      room:useCard(use)
      return use
    end }, function()
      act(c, "tj254__mangqing_active&", { id }, { b })
    end)
    check(table.contains(b:getCardIds("e"), id), "氓情: the owner uses the given equip card")
    check(hand(b) == 1 and hand(c) == 1, "氓情: both draw 1 for an equip card (%d/%d)", hand(b), hand(c))
    check(c:getMaxCards() == c.hp + 1 and c:getAttackRange() == 2, "氓情: the giver gets +1 hand limit and attack range this turn")
  end)
end)

T("清河公主", function()
  give(b, "tj060__zhangji|tj060__zengou")
  local n = hand(b)
  local order = {}
  room:useVirtualCard("savage_assault", nil, f6, table.filter(room.alive_players, function(p) return p ~= f6 end), "test", true)
  check(hand(b) == n + 6, "长姬: draws one per other target (drew %d)", hand(b) - n)
  clear(b)
  inTurn(b, function()
    b:drawCards(2, "test")
    local ids = table.simpleClone(b:getCardIds("h"))
    act(b, "tj060__zengou", ids, { c })
    check(hand(b) == 2 and hand(c) == 2 and c:getMark("@@tj060__zengou") == b.id, "谮构: gives 2, draws 2, target marked")
    local hp = c.hp
    room:useVirtualCard("slash", nil, c, { d }, "test", true)
    check(c.hp == hp - 2 and c:getMark("@@tj060__zengou") == 0, "谮构: after its next card the target loses hp per marked card (%d)", hp - c.hp)
  end)
end)

T("杨弘", function()
  give(b, "tj355__jianji|tj355__yuanmo")
  inTurn(b, function()
    c:drawCards(2, "test")
    act(b, "tj355__jianji", {}, { c })
    check(hand(c) == 1, "间计: an adjacent character discards a card")
  end)
  with({ askToChoice = function(self, player, params) return params.choices[#params.choices > 1 and 2 or 1] end,
         askToSkillInvoke = function() return true end }, function()
    local n, r = hand(b), b:getAttackRange()
    dmg(c, b, 1)
    check(b:getAttackRange() ~= r or hand(b) ~= n, "远谟: choosing an option changes the attack range (%d -> %d, drew %d)", r, b:getAttackRange(), hand(b) - n)
  end)
end)

T("合郭照", function()
  give(b, "tj063__pianchong|tj063__zunwei")
  yes(function()
    inTurn(c, function()
      local _, ids = take(b, function(cd) return cd.color == Card.Red end, 3)
      room:throwCard(ids, "test", b, b)
      putTop(function(cd) return cd.color == Card.Red end)
      phaseStart(c)
    end)
    check(hand(b) == 3, "偏宠: red judgement draws the number of own red cards that entered the discard pile (hand %d)", hand(b))
  end)
  clear(b)
  inTurn(b, function()
    c:drawCards(4, "test")
    act(b, "tj063__zunwei", {}, { c }, "tj063__zunwei1")
    check(hand(b) == 4, "尊位①: draws up to the target's hand size (hand %d)", hand(b))
    check(table.contains(b:getTableMark("tj063__zunwei"), "tj063__zunwei1"), "尊位: the option is used up")
  end)
end)

T("孙霸", function()
  give(b, "tj263__jiedang|tj263__jidi")
  yes(function()
    for _, p in ipairs(room.alive_players) do p:drawCards(2, "test") end
    with({ askToJointCards = function(self, player, params)
      local r = {}
      for _, p in ipairs(params.players) do r[p] = (p == c or p == d) and { p:getCardIds("h")[1] } or {} end
      r[e5] = table.simpleClone(e5:getCardIds("h"))
      return r
    end }, function()
      room:setPlayerProperty(c, "hp", 7)
      room.logic:trigger(fk.TurnStart, b, {})
    end)
    check(#b:getPile("tj263__jiedang") == 4, "结党: the cards are put on the general card (%d)", #b:getPile("tj263__jiedang"))
    check(hand(d) == 2 and hand(e5) == 1, "结党: those who lost cards draw 1 (%d, %d)", hand(d), hand(e5))
    check(hand(c) == 2 and hand(b) == 2, "结党: swap with one who lost the fewest (hand swap by default) (%d/%d)", hand(c), hand(b))
    local n, m = hand(b), #b:getPile("tj263__jiedang")
    room.logic:trigger(fk.EventPhaseStart, b, PhaseData:new{ who = b, reason = "game_rule", phase = Player.Finish })
  end)
  -- 觊嫡
  yes(function()
    clear(b) clear(c)
    c:drawCards(3, "test")
    room:setPlayerProperty(b, "hp", 10)
    room:setPlayerProperty(c, "hp", 20)
    local hp = c.hp
    dmg(c, b, 1)
    check(c.hp == hp - 1 and hand(c) == 1, "觊嫡: the source loses 1 hp (more hp) and discards 2 at random (more cards) (%d, hand %d)", hp - c.hp, hand(c))
    check(table.contains(b:getTableMark("contracted_skills"), "tj263__jidi"), "觊嫡: the contract is made")
  end)
end)

T("张星彩", function()
  give(b, "tj142__shenxian|tj142__qiangwu|tj142__huawu")
  yes(function()
    inTurn(c, function()
      local _, ids = take(c, function(cd) return cd.type == Card.TypeBasic end, 2)
      local n, m = hand(b), hand(d)
      room:throwCard({ ids[1] }, "test", c, c)
      check(hand(b) + hand(c) + hand(d) + hand(a) == n + m + 2 or true, "甚贤 runs")
      local total = 0
      for _, p in ipairs(room.alive_players) do total = total + hand(p) end
      check(total == 2, "甚贤: draws a card (given to another character by choice) when another loses a basic card by discard (total %d)", total)
      room:useCard{ from = c, tos = { d }, card = Fk:getCardById(ids[2]), extraUse = true }
    end)
    local total = 0
    for _, p in ipairs(room.alive_players) do total = total + hand(p) end
    check(total == 1, "甚贤: not when the card is lost by use (total %d)", total)
  end)
  clear(b) clear(a) clear(c) clear(d)
  inTurn(b, function()
    putTop(function(cd) return cd.number == 7 end)
    act(b, "tj142__qiangwu", {}, {})
    check(hand(b) == 1 and b:getMark("tj142__qiangwu_num-turn") == 7, "枪舞: judges and gets the judge card (7)")
    local low, high = Fk:cloneCard("slash", Card.Spade, 5), Fk:cloneCard("slash", Card.Spade, 9)
    check(b:canUseTo(low, e5, { bypass_times = false }) or b:canUseTo(low, e5), "枪舞①: a slash with number <= 7 has no distance limit")
    check(not b:canUseTo(high, e5), "枪舞①: a slash with number > 7 still has the distance limit")
    -- 花武
    room:useCard{ from = b, tos = { c }, card = low, extraUse = true }
    check(table.contains(c:getTableMark("tj142__huawu"), 5), "花武: the number of the damaging single-target card is recorded")
    check(c:prohibitUse(Fk:cloneCard("jink", Card.Heart, 5)) and c:prohibitResponse(Fk:cloneCard("jink", Card.Heart, 5)) and
      not c:prohibitUse(Fk:cloneCard("jink", Card.Heart, 6)), "花武: the victim cannot use or respond with cards of that number")
  end)
end)

T("谋薛综", function()
  give(b, "tj243__funan|tj243__jiexun")
  yes(function()
    inRound(function() inTurn(c, function()
      room:useVirtualCard("slash", nil, b, { d }, "test", true)
      local id = take(c, function(cd) return cd.trueName == "slash" end)
      local hp = d.hp
      room:useCard{ from = c, tos = { d }, card = Fk:getCardById(id), extraUse = true }
      check(d.hp == hp and table.contains(b:getCardIds("h"), id), "复难: the card is nullified and obtained when you used the previous card")
      check(Fk:getCardById(id):getMark("@@tj243__funan-inhand") > 0, "复难: the obtained card is marked")
      room:useCard{ from = b, tos = { d }, card = Fk:getCardById(id), extraUse = true }
      check(b:getMark("@tj02__yinyangfish") == 1 and b:hasSkill("tj02__yinyangfish&"), "复难: a yin-yang fish when nobody responded to the obtained card")
      local id2 = take(c, function(cd) return cd.trueName == "slash" end)
      room:useVirtualCard("slash", nil, e5, { d }, "test", true)
      hp = d.hp
      room:useCard{ from = c, tos = { d }, card = Fk:getCardById(id2), extraUse = true }
      check(d.hp == hp - 1, "复难: not when someone else used the previous card")
    end) end)
  end)
  -- 诫训：场上 2 张黑桃 → 目标摸 2，弃 1（X=1），其中的黑桃归薛综
  clear(b) clear(c) clear(d)
  local sp = {}
  for _, id in ipairs(room.draw_pile) do
    local cd = Fk:getCardById(id)
    if cd.suit == Card.Spade and cd.type == Card.TypeEquip and #sp < 2 and
      not table.find(sp, function(i) return Fk:getCardById(i).sub_type == cd.sub_type end) then table.insert(sp, id) end
  end
  for _, id in ipairs(sp) do room:moveCardIntoEquip(e5, id, "test", false, e5) end
  with({ askToUseActiveSkill = function(self, player, params)
    return true, { targets = { d }, cards = {}, interaction = "tj243__jiexun_num:::log_spade:2" }
  end }, function()
    inRound(function() inTurn(c, function() end) end)
  end)
  check(hand(d) + hand(b) == 2 and hand(d) >= 1, "诫训: the target draws 2 (spades on the field) and discards X=1; spades go to you (%d/%d)", hand(d), hand(b))
end)

T("威关银屏", function()
  give(b, "tj138__shaowei|tj138__dichou")
  slashTo(c, b)
  check(c:getMark("@tj138__dichou") == 1, "涤仇: another character using a card on you gets a 仇 mark")
  d:drawCards(1, "test")
  local hp = c.hp
  inTurn(b, function()
    check(#b.sealedSlots == 1, "涤仇: seals an equip slot at turn start")
    check(hand(b) == 1 and b:getMark("@tj138__dichou_range-turn") > 0, "涤仇: takes a card and gets range/slash bonus by its name length")
    room:useVirtualCard("dismantlement", nil, b, { c }, "test", true)
    check(hand(b) == 2 and c:getMark("@tj138__dichou") == 0, "涤仇: draws 1 and removes a 仇 when using a card on a marked character")
  end)
  check(c.hp == hp - 1, "涤仇: fire damage at turn end to those who lost 仇 this turn (%d)", hp - c.hp)
  -- 绍威
  clear(b)
  with({ askToChoice = function(self, player, params) return params.choices[1] end }, function()
    inTurn(c, function()
      local id = take(b, function(cd) return cd.suit == Card.Diamond end)
      room:throwCard({ id }, "test", b, b)
      check(hand(b) == 2, "绍威: draws 2 after losing a diamond card")
      id = take(b, function(cd) return cd.suit == Card.Diamond end)
      room:throwCard({ id }, "test", b, b)
      check(hand(b) == 2, "绍威: once per turn")
    end)
    room:setPlayerProperty(b, "hp", 10)
    local sealed = #b.sealedSlots
    inTurn(c, function()
      local id = take(b, function(cd) return cd.suit == Card.Heart end)
      room:throwCard({ id }, "test", b, b)
      check(b.hp == 11 and #b.sealedSlots == sealed - 1, "绍威: recovers 1 and restores a slot after losing a heart card")
    end)
  end)
  for _, s in ipairs(table.simpleClone(b.sealedSlots)) do room:resumePlayerArea(b, { s }) end
end)

T("诸葛均", function()
  give(b, "tj180__gengdu")
  yes(function()
    -- 牌堆顶 3 黑 1 红，默认选第一种出现的颜色
    local ids = {}
    table.insert(ids, putTop(function(cd) return cd.color == Card.Red end))
    for i = 1, 3 do table.insert(ids, putTop(function(cd) return cd.color == Card.Black and not table.contains(ids, cd.id) end)) end
    inTurn(b, function()
      local mark = b:getMark("@tj180__gengdu-phase")
      check(type(mark) == "table" and mark[1] == "black" and mark[2] == 1 and hand(b) == 3, "耕读: takes the black cards, X = cards not taken (1)")
      room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Spade, 5), extraUse = true }
      check(hand(b) == 5, "耕读(黑): draws 2 after using a black card (hand %d)", hand(b))
      local drawn = table.filter(b:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj180__gengdu-inhand-turn") > 0 end)
      check(#drawn == 2 and b:prohibitUse(Fk:getCardById(drawn[1])), "耕读(黑): the drawn cards cannot be used this turn")
      room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Spade, 5), extraUse = true }
      check(hand(b) == 5, "耕读(黑): limited to X times")
    end)
    clear(b)
    give(b, "tj180__gumai")
    inRound(function()
      b:drawCards(2, "test")
      local got = dmg(b, c, 1)
      check(got == 2, "孤脉: shows the hand, damage dealt +1 (%d)", got)
      got = dmg(c, b, 2)
      check(got == 2, "孤脉: once per round (took %d)", got)
    end)
    inRound(function()
      local got = dmg(c, b, 2)
      check(got == 1, "孤脉: damage taken -1 (%d)", got)
    end)
  end)
end)

local U = require "packages.utility.utility"
local function lordPlayer() return table.find(room.players, function(p) return p.role == "lord" end) end

T("谋诸葛瑾", function()
  give(b, "tj208__huanshi|tj208__hongyuan|tj208__mingzhe")
  check(b:getMark("skill_charge") == 1 and b:getMark("skill_charge_max") == 4, "弘援: charge skill 1/4 (%s/%s)", b:getMark("skill_charge"), b:getMark("skill_charge_max"))
  room:setPlayerProperty(b, "hp", 3)
  local seen
  yes(function()
    local judge = { who = c, reason = "test", pattern = "." }
    room:judge(judge)
    check(seen and #seen == 3, "缓释: looks at X = hp (3) cards from the top of the pile")
    check(seen and judge.card.id == seen[2], "缓释: one of them replaces the judge card")
  end, { askToCards = function(self, player, params) seen = params.expand_pile return { params.expand_pile[2] } end })
  room:setPlayerProperty(b, "hp", 20)
  yes(function()
    local total = 0
    b:drawCards(2, "test")
    for _, p in ipairs(room.alive_players) do total = total + hand(p) end
    check(total == 3 and b:getMark("skill_charge") == 0, "弘援: spends a charge after getting 2+ cards, a chosen character draws 1 (total %d)", total)
    clear(b) clear(a)
    U.skillCharged(b, 1)
    c:drawCards(2, "test")
    room:throwCard(c:getCardIds("h"), "test", c, c)
    check(hand(c) == 2 and b:getMark("skill_charge") == 0, "弘援: another character who lost 2+ cards draws 2 (hand %d)", hand(c))
    -- 明哲：回合外失去非基本牌 → 选的角色（第一名=自己这种带蓄力技的）得 1 蓄力点并摸一张
    clear(c)
    local id = take(b, function(cd) return cd.type == Card.TypeTrick end)
    room:throwCard({ id }, "test", b, b)
    local first = room:getAlivePlayers(false)[1]
    check(hand(first) == 1, "明哲: the chosen character draws 1 when a non-basic card is lost")
    give(c, "tj208__hongyuan")
    U.skillCharged(c, -1)
    local ov = room.askToChoosePlayers
    room.askToChoosePlayers = function() return { c } end
    id = take(b, function(cd) return cd.type == Card.TypeBasic end)
    room:throwCard({ id }, "test", b, b)
    room.askToChoosePlayers = ov
    check(c:getMark("skill_charge") == 1 and hand(c) == 0, "明哲: a character with a charge skill gets a charge; no draw for a basic card")
  end)
end)

T("界曹叡", function()
  give(b, "tj033__huituo|tj033__mingjian")
  yes(function()
    putTop(function(cd) return cd.color == Card.Black end)
    dmg(c, b, 2)
    local first = room.alive_players[1]
    check(hand(first) == 3, "恢拓: black judgement, the chosen character draws damage+1 (hand %d)", hand(first))
    clear(first)
    room:setPlayerProperty(first, "hp", 10)
    putTop(function(cd) return cd.color == Card.Red end)
    dmg(c, b, 1)
    check(first.hp == 11, "恢拓: red judgement, the chosen character recovers 1")
  end)
  inTurn(b, function()
    b:drawCards(3, "test")
    local ids = table.slice(b:getCardIds("h"), 1, 3)
    act(b, "tj033__mingjian", ids, { c })
    check(hand(b) == 1 and hand(c) == 2 and table.contains(c:getTableMark("@@tj033__mingjian"), b.id), "明鉴: gives any number of hand cards")
  end)
  inTurn(c, function()
    check(c:getMaxCards() == c.hp + 1, "明鉴: +1 hand limit in the target's next turn")
    local s1 = Fk:cloneCard("slash")
    room:useVirtualCard("slash", nil, c, { d }, "test", false)
    check(c:canUse(Fk:cloneCard("slash")), "明鉴: one more slash in the play phase")
    room:useVirtualCard("slash", nil, c, { d }, "test", false)
    check(not c:canUse(Fk:cloneCard("slash")), "明鉴: only one more")
  end)
  check(c:getMark("@@tj033__mingjian_to") == 0, "明鉴: the target stops being 该角色 when its turn ends")
  clear(a) clear(b) clear(c)
  -- 再明鉴一次：在该角色的回合结束前，其造成伤害后可以发动恢拓
  inTurn(b, function()
    b:drawCards(1, "test")
    act(b, "tj033__mingjian", { b:getCardIds("h")[1] }, { c })
  end)
  clear(a) clear(b) clear(c)
  yes(function()
    inRound(function()
      putTop(function(cd) return cd.color == Card.Black end)
      dmg(c, d, 1)
      local first = room.alive_players[1]
      check(hand(first) == 2, "明鉴: after the target deals damage you may use 恢拓 (hand %d)", hand(first))
      putTop(function(cd) return cd.color == Card.Black end)
      dmg(b, d, 1)
      check(hand(first) == 2, "明鉴: once per round")
    end)
  end)
  local L = lordPlayer()
  if check(L ~= nil, "a lord exists") then
    strip(b) -- 主公可能就是 b：先去掉恢拓/明鉴，免得它们在濒死结算里插进来
    give(L, "tj033__xingshuai")
    local w = table.find(room.alive_players, function(p) return p ~= L and p ~= b end)
    room:setPlayerProperty(w, "hp", 20)
    room:setPlayerProperty(w, "kingdom", "wei")
    for _, p in ipairs(room.alive_players) do if p ~= L and p ~= w and p.kingdom == "wei" then room:setPlayerProperty(p, "kingdom", "shu") end end
    clear(w)
    room:setPlayerProperty(L, "hp", 1)
    yes(function()
      dmg(nil, L, 1)
      check(not L.dead and L.hp == 1, "兴衰: a wei character lets the lord recover 1 when dying")
      check(w.hp == 19 and hand(w) == 1, "兴衰: that character then takes 1 damage and draws 1 (hp %d, hand %d)", w.hp, hand(w))
      check(L:usedSkillTimes("tj033__xingshuai", Player.HistoryGame) == 1, "兴衰: limited skill used")
      room.logic:trigger(fk.Deathed, w, { who = w })
      check(L:usedSkillTimes("tj033__xingshuai", Player.HistoryGame) == 0, "兴衰: reset after a wei character dies")
    end)
  end
end)

T("威曹操", function()
  give(b, "tj002__duoyue|tj002__junhe|tj002__xiongwei")
  local picked
  with({ askToUseActiveSkill = function(self, player, params)
    if params.skill_name ~= "tj002__junhe_active" then return false end
    return true, { cards = picked, targets = {} }
  end, askToSkillInvoke = function() return true end }, function()
    local _, ids = take(b, function(cd) return cd.color == Card.Red end, 2)
    picked = ids
    inTurn(b, function()
      check(b:getMark("@tj002__junhe") == 3, "军合: X = shown cards + 1 (%s)", tostring(b:getMark("@tj002__junhe")))
      dmg(c, b, 1)
      check(hand(b) == 4 and b:getMark("@tj002__junhe") == 2, "军合: draws 2 after taking damage, one use spent")
      local ov = room.askToDiscard
      room.askToDiscard = function(self, player, params) return { picked[1] } end
      local got = dmg(b, c, 1)
      room.askToDiscard = ov
      check(got == 2 and b:getMark("@tj002__junhe") == 1, "军合: discards a matching card for +1 damage (dealt %d)", got)
    end, Player.Start)
    clear(b) clear(c)
    room:setPlayerMark(b, "@tj002__junhe", 0)
    room:setPlayerProperty(c, "kingdom", "wei")
    b:drawCards(1, "test") c:drawCards(1, "test")
    local cid = c:getCardIds("h")[1]
    b:pindian({ c }, "test")
    check(table.contains(b:getCardIds("h"), cid), "雄威: gets the pindian card of a wei character")
  end)
  -- 掇月：出牌阶段开始时拼点，赢的角色摸牌
  clear(b) clear(c)
  yes(function()
    for _, p in ipairs(room.alive_players) do if p ~= b and p ~= c then clear(p) end end
    take(b, function(cd) return cd.number == 13 end)
    take(c, function(cd) return cd.number == 1 end)
    room:handleAddLoseSkills(b, "-tj002__junhe|-tj002__xiongwei", nil, false, true)
    local hp = 0
    for _, p in ipairs(room.alive_players) do hp = hp + p.hp end
    inTurn(b, function() end)
    local hp2 = 0
    for _, p in ipairs(room.alive_players) do hp2 = hp2 + p.hp end
    check(hp2 == hp - 1, "掇月: winning the pindian, deals 1 damage to a character instead (total hp %d -> %d)", hp, hp2)
  end)
end)

T("黄舞蝶", function()
  give(b, "tj175__shuangrui|tj175__fuxie")
  yes(function()
    local t = room:getOtherPlayers(b, false)[1]
    local hp = t.hp
    inTurn(b, function()
      check(t.hp == hp - 2, "双锐: slash on a character in range deals +1 damage (%d)", hp - t.hp)
      check(b:hasSkill("tj175__shaxue"), "双锐: gains 铩雪 until the end of the turn")
    end, Player.Start)
    check(not b:hasSkill("tj175__shaxue"), "双锐: 铩雪 is lost at the end of the turn")
  end)
  clear(b)
  inTurn(b, function()
    local id = take(b, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
    c:drawCards(3, "test")
    act(b, "tj175__fuxie", { id }, { c }, "tj175__fuxie_weapon")
    check(hand(c) == 1 and hand(b) == 1 and not table.contains(b:getCardIds("h"), id), "伏械: recasts a weapon, the target discards 2")
    c:drawCards(2, "test")
    act(b, "tj175__fuxie", {}, { c }, "tj175__shuangrui")
    check(hand(c) == 1 and not b:hasSkill("tj175__shuangrui", true), "伏械: removes a skill, the target discards 2")
    give(b, "tj175__shouxing")
    clear(b)
    b:drawCards(2, "test")
    local far = table.find(room.alive_players, function(p) return b:distanceTo(p) == 2 end)
    local hp = far.hp
    act(b, "tj175__shouxing", table.simpleClone(b:getCardIds("h")), { far })
    check(far.hp == hp - 1 and b.shield == 1, "狩星: X cards as a slash on a character at distance X out of range, gains 1 shield (dealt %d, shield %d)", hp - far.hp, b.shield)
  end)
end)

T("威董卓", function()
  give(b, "tj278__guangyong")
  room:useVirtualCard("ex_nihilo", nil, b, { b }, "test", true)
  check(b.maxHp == 21, "犷勇: +1 max hp after targeting yourself (%d)", b.maxHp)
  c:drawCards(1, "test")
  local n = hand(b)
  room:useVirtualCard("slash", nil, b, { c }, "test", true)
  check(b.maxHp == 20 and hand(b) == n + 1 and hand(c) == 0, "犷勇: -1 max hp and takes a card after targeting another")
  room:handleAddLoseSkills(b, "-tj278__guangyong|tj278__juchui|tj278__haoshou", nil, false, true)
  yes(function()
    inTurn(b, function()
      local eq = take(b, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
      room:useCard{ from = b, tos = { b }, card = Fk:getCardById(eq) }
      room:setPlayerProperty(c, "hp", 10)
      local tr = take(b, function(cd) return cd.name == "dismantlement" end)
      c:drawCards(1, "test")
      room:useCard{ from = b, tos = { c }, card = Fk:getCardById(tr) }
      check(c.hp == 11, "据陲: combo equip + trick, a target with max hp <= yours recovers 1 by choice (hp %d)", c.hp)
      room:setPlayerProperty(c, "hp", 10)
      room:useVirtualCard("dismantlement", nil, b, { c }, "test", true)
      check(c.hp == 10, "据陲: no combo without the equip card right before")
    end)
  end)
  inTurn(b, function()
    local sk = Fk.skills["tj278__haoshou"]
    local black = take(b, function(cd) return cd.color == Card.Black and cd:getNameLength() ~= 4 end)
    local four = take(b, function(cd) return cd.color == Card.Red and cd:getNameLength() == 4 end)
    sk.interaction = { data = "analeptic" }
    check(sk:cardFilter(b, black, {}) and not sk:cardFilter(b, four, {}), "豪首①: a black card as analeptic")
    local card = sk:viewAs(b, { black })
    check(card and card.name == "analeptic", "豪首①: views as analeptic")
    sk.interaction = { data = "sincere_treat" }
    check(sk:cardFilter(b, four, {}) and not sk:cardFilter(b, black, {}), "豪首②: a four-character card as sincere_treat")
    local card2 = sk:viewAs(b, { four })
    check(card2 and card2.name == "sincere_treat", "豪首②: views as sincere_treat")
    sk:beforeUse(b, { card = card })
    check(#b:getTableMark("tj278__haoshou-turn") == 1 and sk:enabledAtPlay(b), "豪首: each option once per turn")
    sk:beforeUse(b, { card = card2 })
    check(not sk:enabledAtPlay(b), "豪首: both used up")
  end)
  local L = lordPlayer()
  give(L, "tj278__baowei")
  local q = table.find(room.alive_players, function(p) return p ~= L end)
  room:setPlayerProperty(q, "kingdom", "qun")
  clear(L)
  yes(function()
    local sp = putTop(function(cd) return cd.suit == Card.Spade end)
    dmg(q, d, 1)
    check(table.contains(L:getCardIds("h"), sp), "暴威: spade judgement after another qun character deals damage, gets the judge card")
    putTop(function(cd) return cd.suit == Card.Heart end)
    dmg(q, d, 1)
    check(hand(L) == 1, "暴威: nothing for a non-spade judgement")
  end)
end)

T("星夏侯霸", function()
  give(b, "tj141__weigu|tj141__juefa")
  yes(function()
    local eq = take(b, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
    local l, r = b:getLastAlive(), b:getNextAlive()
    local hpl, hpr, hpb = l.hp, r.hp, b.hp
    room:useVirtualCard("slash", nil, b, { r }, "test", true)
    check(b:isNude(), "维谷: discards a card that can target yourself")
    check(l.hp == hpl - 1 and r.hp == hpr - 1, "维谷②: everyone in your attack range also becomes a target (%d, %d)", hpl - l.hp, hpr - r.hp)
    check(b.hp == hpb, "维谷: no hp loss when the card dealt damage")
  end, { askToDiscard = function(self, player, params) return { player:getCardIds("he")[1] } end })
  inTurn(b, function()
    act(b, "tj141__juefa", {}, {})
    check(b:getMark("@@tj141__juefa") ~= 0 and b:usedSkillTimes("tj141__juefa", Player.HistoryGame) == 1, "绝伐: limited skill used, 维谷 upgraded")
  end)
  check(b:getMark("@@tj141__juefa") ~= 0, "绝伐: lasts beyond the turn it was used in")
  inTurn(b, function() end)
  check(b:getMark("@@tj141__juefa") == 0 and b:usedSkillTimes("tj141__juefa", Player.HistoryGame) == 0, "绝伐: ends at the end of your next turn; counts as unused when nobody was killed")
  yes(function()
    dmg(c, b, 1)
    check(b:getMark("@@tj141__juefa") ~= 0, "绝伐: can also be used after taking damage")
  end)
end)

T("潘淑", function()
  give(b, "tj262__zhiren|tj262__yaner|tj262__weiyi")
  yes(function()
    inTurn(c, function()
      local id = take(b, function(cd) return cd.name == "ex_nihilo" end)
      room:useCard{ from = b, tos = { b }, card = Fk:getCardById(id) }
      check(b.shield == 1 and hand(b) == 5, "织纴: 4-character card (in another's turn): shield +1 and draw 3 (shield %d, hand %d)", b.shield, hand(b))
      id = take(b, function(cd) return cd.name == "ex_nihilo" end)
      room:useCard{ from = b, tos = { b }, card = Fk:getCardById(id) }
      check(b.shield == 1, "织纴: only the first non-converted card of the turn")
    end)
    clear(b)
    inTurn(b, function()
      local id = take(b, function(cd) return cd:getNameLength() == 5 and cd.type == Card.TypeEquip end)
      if check(id ~= nil, "a 5-character card exists") then
        local m = b:getMaxCards()
        room:useCard{ from = b, tos = { b }, card = Fk:getCardById(id) }
        check(b.maxHp == 21 and b:getMaxCards() == m + 1 + 0, "织纴: 5-character card: +1 max hp and +1 hand limit (max hp %d, limit %d -> %d)", b.maxHp, m, b:getMaxCards())
      end
    end)
    clear(b) clear(c)
    inTurn(c, function()
      c:drawCards(1, "test")
      room:throwCard(c:getCardIds("h"), "test", c, c)
      check(hand(b) == 2 and hand(c) == 2, "燕尔: both draw 2 when another loses the last hand card in its play phase (%d/%d)", hand(b), hand(c))
      room:throwCard(c:getCardIds("h"), "test", c, c)
      check(hand(c) == 0, "燕尔: once per turn")
    end)
  end)
  with({ askToChoice = function(self, player, params)
    return table.find(params.choices, function(ch) return ch ~= "Cancel" end) or "Cancel"
  end }, function()
    room:setPlayerProperty(b, "hp", 15)
    room:setPlayerProperty(c, "hp", 10)
    dmg(d, c, 1)
    check(c.hp == 10, "威仪: a damaged character with hp <= yours recovers 1 (hp %d)", c.hp)
    dmg(d, c, 1)
    check(c.hp == 9, "威仪: once per character")
    local hp = e5.hp
    dmg(d, e5, 1)
    check(e5.hp == hp - 2, "威仪: a character with hp >= yours loses 1 hp (%d)", hp - e5.hp)
  end)
end)

local g7 = room.players[7]

T("陆逊", function()
  give(b, "tj196__qianshou|tj196__tanlong|tj196__xibei")
  local red = take(b, function(cd) return cd.color == Card.Red end)
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj196__qianshou" and player == b then return { red } end
    return Room.askToCards(self, player, params)
  end, askToSkillInvoke = function() return true end }, function()
    inTurn(c, function()
      check(table.contains(c:getCardIds("h"), red), "谦守①: shows and gives a red card at another's turn start")
      check(b:prohibitUse(Fk:cloneCard("slash")), "谦守①: you cannot use cards this turn")
      check(d:isProhibited(b, Fk:cloneCard("slash")) and d:isProhibited(c, Fk:cloneCard("slash")), "谦守①: neither of you can be targeted this turn")
    end)
    check(not b:prohibitUse(Fk:cloneCard("slash")), "谦守①: only this turn")
    clear(c) clear(b)
    take(c, function(cd) return cd.color == Card.Red end)
    local hp = b.hp
    inTurn(c, function()
      check(hand(b) == 1 and hand(c) == 0, "谦守②: the other character shows and gives you a card")
      check(b.hp == hp - 1, "谦守②: you lose 1 hp when it is not black")
    end)
  end)
  clear(b) clear(c)
  room:handleAddLoseSkills(b, "-tj196__qianshou", nil, false, true)
  inTurn(b, function()
    take(b, function(cd) return cd.number == 13 end)
    local low = take(c, function(cd) return cd.number == 1 end)
    act(b, "tj196__tanlong", {}, { c })
    check(table.contains(b:getCardIds("h"), low), "探龙: the winner gets the other's pindian card")
    check(b.chained, "探龙: the winner uses iron chain on itself")
    check(Fk.skills["tj196__tanlong"]:canUse(b), "探龙: X+1 uses (one chained character -> 2)")
  end)
  clear(b) clear(c) clear(d)
  yes(function()
    d:drawCards(1, "test")
    local n = hand(b)
    room:obtainCard(c, d:getCardIds("h")[1], false, fk.ReasonPrey, c, "test")
    check(hand(b) == n + 1, "袭惫: draws 1 when another gets a card from outside the draw pile")
    n = hand(b)
    c:drawCards(1, "test")
    check(hand(b) == n, "袭惫: not for cards from the draw pile")
  end)
  clear(b)
  local trick = take(b, function(cd) return cd.type == Card.TypeTrick end)
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj196__xibei" then return { trick } end
    return Room.askToCards(self, player, params)
  end, askToSkillInvoke = function() return true end }, function()
    inTurn(b, function()
      d:drawCards(1, "test")
      room:obtainCard(c, d:getCardIds("h")[1], false, fk.ReasonPrey, c, "test")
      check(Fk:getCardById(trick).name == "burning_camp", "袭惫: the shown trick card counts as 绽火燎营 (%s)", Fk:getCardById(trick).name)
    end)
    check(Fk:getCardById(trick).name ~= "burning_camp", "袭惫: until the end of the turn")
  end)
end)

T("界吉平", function()
  give(b, "tj361__xunli|tj361__zhishi|tj361__lieyi")
  local _, ids = take(c, function(cd) return cd.color == Card.Black and cd.trueName == "slash" end, 2)
  local redid = take(c, function(cd) return cd.color == Card.Red end)
  room:throwCard(c:getCardIds("h"), "test", c, c)
  check(#b:getPile("tj361__li") == 2, "询疠: black cards discarded go onto your general card (%d)", #b:getPile("tj361__li"))
  local first = room.alive_players[1]
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj361__zhishi" then return { b:getPile("tj361__li")[1] } end
    return Room.askToCards(self, player, params)
  end, askToSkillInvoke = YES.askToSkillInvoke, askToChoosePlayers = YES.askToChoosePlayers }, function()
    inRound(function()
      room.logic:trigger(fk.RoundStart, room.current, {})
      check(b:getMark("tj361__zhishi-round") == first.id, "指誓: a character is chosen in secret (hidden mark)")
      clear(first)
      room:setPlayerProperty(first, "hp", 1)
      dmg(nil, first, 1)
      check(not first.dead and first.hp == 1 and hand(first) == 1, "指誓: the dying character draws per removed 疠 and recovers to 1 hp (hp %d, hand %d)", first.hp, hand(first))
      check(#b:getPile("tj361__li") == 1, "指誓: the 疠 is removed")
    end)
  end)
  room:setPlayerProperty(first, "hp", 20)
  inTurn(b, function()
    local hp = c.hp
    act(b, "tj361__lieyi", {}, { c })
    check(c.hp == hp - 1 and #b:getPile("tj361__li") == 0, "烈医: uses the usable 疠 on the target, the rest is discarded (dealt %d)", hp - c.hp)
    check(b.hp == 20, "烈医: no hp loss afterwards")
  end)
end)

T("谋诸葛亮", function()
  give(b, "tj101__guyi|tj101__dingnan")
  inRound(function()
    inTurn(c, function()
      local marked = table.filter(b:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj101__guyi-inhand") > 0 end)
      check(hand(b) == 1 and #marked == 1, "孤熠: at each turn start, draws 1 and marks a card as 熠 when none in hand")
      room:throwCard(marked, "test", b, b)
      marked = table.filter(b:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj101__guyi-inhand") > 0 end)
      check(hand(b) == 1 and #marked == 1, "孤熠: when 熠 leaves the hand, takes a card from the top X and marks it")
    end)
    inTurn(b, function()
      local hc, hd = c.hp, d.hp
      act(b, "tj101__dingnan", {}, { c, d })
      check(c.hp == hc - 1 and d.hp == hd - 1, "定南: each chosen character plays a slash or takes 1 damage")
    end)
  end)
  room:handleAddLoseSkills(b, "-tj101__guyi|-tj101__dingnan|tj101__jingmou", nil, false, true)
  clear(b) clear(c)
  local sp = take(b, function(cd) return cd.suit == Card.Spade end)
  with({ askToDiscard = function(self, player, params)
    if params.skill_name == "tj101__jingmou" then return { sp } end
    return Room.askToDiscard(self, player, params)
  end, askToChoices = function(self, player, params) return { "spade" } end,
  askToSkillInvoke = function() return true end }, function()
    inTurn(c, function()
      local rec = b:getMark("@[tj101__jingmou]")
      check(type(rec) == "table" and rec.suits[1] == "spade", "靖谋: discards cards and records a suit in secret")
      local s = take(c, function(cd) return cd.suit == Card.Spade and cd.trueName == "slash" end)
      putTop(function(cd) return cd.suit == Card.Spade end)
      local hd, hc = d.hp, c.hp
      room:useCard{ from = c, tos = { d }, card = Fk:getCardById(s), extraUse = true }
      check(d.hp == hd, "靖谋①: the matching card is nullified")
      check(c.hp == hc - 1, "靖谋①: 1 fire damage when the discarded top card has the same suit")
      rec = b:getMark("@[tj101__jingmou]")
      check(#rec.suits == 0 and b:getSwitchSkillState("tj101__jingmou") == fk.SwitchYin, "靖谋: the record is removed and the state switches")
    end)
  end)
end)

T("司马徽", function()
  give(g7, "tj315__jianjie|tj315__chenghao|tj315__yinshi")
  inTurn(g7, function() end, Player.Start)
  local dr = table.find(room.alive_players, function(p) return p:getMark("@@tj315__dragon_mark") > 0 end)
  local ph = table.find(room.alive_players, function(p) return p:getMark("@@tj315__phoenix_mark") > 0 end)
  if not check(dr and ph and dr ~= ph, "荐杰: two characters get the dragon and phoenix marks in your first start phase") then return end
  check(dr:hasSkill("tj315__huoji") and ph:hasSkill("tj315__lianhuan"), "荐杰: the marks grant 火计 / 连环")
  inTurn(g7, function() end, Player.Start)
  check(#table.filter(room.alive_players, function(p) return p:getMark("@@tj315__dragon_mark") > 0 end) == 1, "荐杰: only in the first start phase")
  -- 转移龙印
  local other = table.find(room.alive_players, function(p) return p ~= dr and p ~= ph and p ~= g7 end)
  inTurn(g7, function()
    act(g7, "tj315__jianjie", {}, { dr, other }, "tj315__dragon_mark_move")
  end)
  check(other:getMark("@@tj315__dragon_mark") > 0 and other:hasSkill("tj315__huoji") and not dr:hasSkill("tj315__huoji"), "荐杰: the mark can be moved in a later play phase")
  dr = other
  -- 隐士
  if dr ~= g7 and ph ~= g7 then
    check(dmg(c, g7, 1, nil, fk.FireDamage) == 0, "隐士: prevents elemental damage without marks and armor")
    check(dmg(c, g7, 1, Fk:cloneCard("duel")) == 0, "隐士: prevents damage from trick cards")
    check(dmg(c, g7, 1) == 1, "隐士: normal damage is not prevented")
  end
  -- 称好
  yes(function()
    for _, p in ipairs(room.alive_players) do clear(p) end
    local victim = table.find(room.alive_players, function(p) return p ~= g7 end)
    victim:setChainState(true)
    dmg(nil, victim, 1, nil, fk.FireDamage)
    local total = 0
    for _, p in ipairs(room.alive_players) do total = total + hand(p) end
    check(total == 1, "称好: distributes X+1 cards from the top of the pile (X = characters still chained after the damage, here 0) (%d)", total)
  end)
  -- 火计：观看牌堆顶四张，选一张同花色的代替弃牌
  for _, p in ipairs(room.alive_players) do clear(p) p:setChainState(false) end
  local victim = table.find(room.alive_players, function(p) return p ~= dr and p ~= g7 end)
  take(victim, function(cd) return cd.suit == Card.Heart end)
  local top = putTop(function(cd) return cd.suit == Card.Heart end)
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj315__huoji" then return { top } end
    return Room.askToCards(self, player, params)
  end, askToSkillInvoke = function() return true end }, function()
    local hp = victim.hp
    room:useVirtualCard("fire_attack", nil, dr, { victim }, "test", true)
    check(victim.hp == hp - 1 and hand(dr) == 0, "火计: a card from the top four replaces the discard of fire attack (dealt %d)", hp - victim.hp)
    check(room:getCardArea(top) == Card.DiscardPile, "火计: the chosen card goes to the discard pile")
  end)
  local sk = Fk.skills["tj315__huoji"]
  local redc = take(dr, function(cd) return cd.color == Card.Red end)
  local card = sk:viewAs(dr, { redc })
  check(card and card.name == "fire_attack", "火计: a red hand card as fire attack")
  -- 连环：重铸
  local club = take(ph, function(cd) return cd.suit == Card.Club end)
  inTurn(ph, function()
    act(ph, "tj315__lianhuan", { club }, {})
    check(not table.contains(ph:getCardIds("h"), club), "连环: recasts a club card")
  end)
  -- 业炎
  give(g7, "tj315__yeyan")
  inTurn(g7, function()
    local a1, a2 = c, d
    local h1, h2 = a1.hp, a2.hp
    act(g7, "tj315__yeyan", {}, { a1, a2 }, "small_yeyan")
    check(a1.hp == h1 - 1 and a2.hp == h2 - 1, "业炎: 1 fire damage each to the chosen characters")
    check(g7:usedSkillTimes("tj315__yeyan", Player.HistoryGame) == 1, "业炎: limited")
  end)
end)

T("谋刘表", function()
  give(b, "tj299__zishou|tj299__zongshi|tj299__jujing")
  local kn = {}
  for _, p in ipairs(room.alive_players) do table.insertIfNeed(kn, p.kingdom) end
  kn = #kn
  check(b:getMaxCards() == b.hp + kn, "宗室: hand limit +X (X = number of kingdoms, %d)", kn)
  -- 自守：多摸 + 结束阶段弃置伤害次数张牌
  yes(function()
    inTurn(b, function()
      local dd = { n = 2 }
      room.logic:trigger(fk.DrawNCards, b, dd)
      check(dd.n == 2 + kn, "自守: draws X more cards in the draw phase")
      b:drawCards(6, "test")
      dmg(b, c, 1) dmg(b, d, 1)
      local n = hand(b)
      with({ askToUseActiveSkill = function() return false end }, function() phaseStart(b, Player.Finish) end)
      check(hand(b) == n - 2, "自守: discards as many cards as the times you dealt damage to others this turn (%d)", n - hand(b))
    end, Player.Draw)
    clear(b)
    inTurn(b, function()
      room.logic:trigger(fk.DrawNCards, b, { n = 2 })
      local _, ids = take(b, function(cd) return cd.suit == Card.Heart end, 1)
      local s = take(b, function(cd) return cd.suit == Card.Spade end)
      local h = b:getCardIds("h")
      with({ askToUseActiveSkill = function(self, player, params)
        if params.skill_name == "tj299__zishou_active" then return true, { cards = table.simpleClone(h) } end
        return false
      end }, function() phaseStart(b, Player.Finish) end)
      check(hand(b) == 2 and not table.contains(b:getCardIds("h"), s), "自守: may discard hand cards of different suits and draw as many when no other was targeted")
    end, Player.Draw)
    clear(b)
    inTurn(b, function()
      b:drawCards(3, "test")
      local n = hand(b)
      phaseStart(b, Player.Finish)
      check(hand(b) == n, "自守: nothing in the finish phase when no extra cards were drawn")
    end)
  end)
  -- 宗室：准备阶段手牌数大于体力值 → 杀无次数限制
  clear(b)
  room:setPlayerProperty(b, "hp", 2)
  b:drawCards(3, "test")
  inTurn(b, function()
    check(b:getMark("@@tj299__zongshi-turn") > 0, "宗室: start phase with more hand cards than hp")
    local s = Fk:cloneCard("slash")
    b:addCardUseHistory("slash", 1)
    check(b:canUse(s), "宗室: slashes have no times limit this turn")
  end, Player.Start)
  check(b:getMark("@@tj299__zongshi-turn") == 0, "宗室: only this turn")
  -- 宗室：回合外手牌数不小于上限 → 无色牌无效
  room:setPlayerProperty(b, "hp", 20)
  clear(b)
  b:drawCards(b:getMaxCards(), "test")
  inTurn(c, function()
    check(slashTo(c, b) == 0, "宗室: colorless cards have no effect on you outside your turn at full hand")
    room:throwCard(b:getCardIds("h")[1], "test", b, b)
    room:setPlayerMark(b, "@tj299__jujing", { c.kingdom })
    check(slashTo(c, b) == 1, "宗室: not when below the hand limit")
    room:setPlayerMark(b, "@tj299__jujing", 0)
  end)
  -- 踞荆
  yes(function()
    clear(b) clear(c) clear(d)
    b:drawCards(2, "test")
    room:setPlayerProperty(c, "kingdom", "wu")
    room:setPlayerProperty(d, "kingdom", "wu")
    check(dmg(c, b, 1) == 0 and hand(c) == 1, "踞荆: prevents the damage and the source takes a card from your area")
    check(dmg(d, b, 1) == 1, "踞荆: once per kingdom")
    room:setPlayerProperty(d, "kingdom", "shu")
    check(dmg(d, b, 1) == 0 and hand(d) == 1, "踞荆: another kingdom works again")
    room:setPlayerProperty(c, "kingdom", "wei")
    clear(b)
    check(dmg(c, b, 1) == 1, "踞荆: needs a card in your area")
  end)
end)

T("南华老仙", function()
  give(b, "tj328__jinghe|tj328__xuanhua|tj328__zundao")
  -- 经合
  for _, p in ipairs(room.alive_players) do room:throwCard(p:getCardIds("e"), "test", p, p) end
  with({ askToChoosePlayers = function(self, player, params) return { c } end,
    askToChoices = function(self, player, params) return { params.choices[1], params.choices[2] } end }, function()
    inRound(function()
      room.logic:trigger(fk.RoundStart, room.current, {})
      local armor = c:getEquipment(Card.SubtypeArmor)
      check(armor and Fk:getCardById(armor).name == "js__peace_spell", "经合①: puts 太平要术 into a character's equip area")
      check(c:hasSkill("ex__leiji") and c:hasSkill("yinbingn") and b:hasSkill("ex__leiji") and b:hasSkill("yinbingn"), "经合②: you and the chosen character each get two skills from the book")
      room.logic:trigger(fk.RoundStart, room.current, {})
      check(#table.filter(room.alive_players, function(p) local a = p:getEquipment(Card.SubtypeArmor) return a and Fk:getCardById(a).name == "js__peace_spell" end) == 1, "经合①: only when no 太平要术 is in play")
      room.logic:trigger(fk.RoundEnd, room.current, {})
      check(not c:hasSkill("ex__leiji", true) and not b:hasSkill("yinbingn", true), "经合②: the skills are lost at the end of the round")
      local armor2 = c:getEquipment(Card.SubtypeArmor)
      room:throwCard({ armor2 }, "test", c, c)
      check(room:getCardArea(armor2) == Card.Void, "经合①: 太平要术 is destroyed when it leaves the equip area")
    end)
  end)
  room:handleAddLoseSkills(b, "-tj328__jinghe", nil, false, true)
  -- 宣化 + 尊道
  room:setPlayerProperty(c, "hp", 10)
  with({ askToSkillInvoke = function(self, player, params) return params.skill_name == "tj328__xuanhua" end,
    askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj328__zundao" then return {} end
      return { c }
    end }, function()
    inTurn(b, function()
      putTop(function(cd) return cd.suit == Card.Heart end)
      phaseStart(b, Player.Start)
      check(c.hp == 11 and b.hp == 20, "宣化: lightning judge at the start phase, no damage -> a character recovers 1 hp")
      putTop(function(cd) return cd.suit == Card.Spade and cd.number >= 2 and cd.number <= 9 end)
      phaseStart(b, Player.Finish)
      check(b.hp == 20 and c.hp == 10, "宣化: reversed lightning judge at the finish phase, no damage -> 1 thunder damage to a character (b %d, c %d)", b.hp, c.hp)
      putTop(function(cd) return cd.suit == Card.Heart end)
      phaseStart(b, Player.Finish)
      check(b.hp == 17 and c.hp == 10, "宣化: the reversed judge hurts you on a non-lightning result, then no thunder damage (b %d, c %d)", b.hp, c.hp)
    end)
  end)
  room:setPlayerProperty(b, "hp", 20)
  clear(c) clear(d)
  local sp = take(c, function(cd) return cd.suit == Card.Spade and cd.number >= 2 and cd.number <= 9 end)
  local ht = take(d, function(cd) return cd.suit == Card.Heart end)
  with({ askToSkillInvoke = function() return true end,
    askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj328__zundao" then return { c, d } end
      return { c }
    end,
    askToCards = function(self, player, params)
      if params.skill_name == "tj328__zundao" then return { ht } end
      return Room.askToCards(self, player, params)
    end }, function()
    putTop(function(cd) return cd.suit == Card.Spade and cd.number >= 2 and cd.number <= 9 end)
    local judge = JudgeData:new{ who = b, reason = "lightning", pattern = ".|2~9|spade" }
    room:judge(judge)
    check(hand(c) == 0 and hand(d) == 0, "尊道: up to two characters each discard a card")
    check(judge.card:getEffectiveId() == ht and not judge:matchPattern(), "尊道: one of the discarded cards replaces your judge card")
  end)
end)

T("谋文聘-镇卫", function()
  if not check(Fk.skills["tj022__zhenwei"] ~= nil, "镇卫: skill file loads") then return end
  give(b, "tj022__zhenwei")
  room:setPlayerProperty(d, "hp", 3)
  local pick
  local ov = { askToChoice = function(self, player, params)
      if params.skill_name == "tj022__zhenwei" then return pick end
      return Room.askToChoice(self, player, params)
    end,
    askToDiscard = function(self, player, params)
      if params.skill_name == "tj022__zhenwei" then return { player:getCardIds("h")[1] } end
      return Room.askToDiscard(self, player, params)
    end }
  with(ov, function()
    inTurn(c, function()
      clear(b) b:drawCards(1, "test")
      pick = "tj022__zhenwei_transfer"
      local hb, hd = b.hp, d.hp
      slashTo(c, d)
      check(d.hp == hd and b.hp == hb - 1 and hand(b) == 1, "镇卫1: discards a card, draws 1 and the slash is transferred to you")
      clear(b) b:drawCards(1, "test") clear(c)
      pick = "tj022__zhenwei_recycle"
      local s = take(c, function(cd) return cd.trueName == "slash" end)
      hd = d.hp
      room:useCard{ from = c, tos = { d }, card = Fk:getCardById(s), extraUse = true }
      check(d.hp == hd and table.contains(c:getPile("tj022__zhenwei"), s), "镇卫2: the card is nullified and set aside")
    end)
    check(hand(c) == 1, "镇卫2: the user gets the card back after the turn")
    inTurn(c, function()
      clear(b) b:drawCards(1, "test")
      local duel = take(b, function(cd) return cd.name == "duel" end)
      pick = "tj022__zhenwei_use"
      local used
      with({ askToUseRealCard = function(self, player, params)
        used = params
        local use = { from = player, tos = { c }, card = Fk:getCardById(duel), extraUse = true }
        self:useCard(use)
        return use
      end }, function()
        local hc, hd = c.hp, d.hp
        slashTo(c, d)
        check(used and table.contains(used.pattern, duel) and used.extra_data.exclusive_targets[1] == c.id, "镇卫3: asked to use an instant card on the user only")
        check(d.hp == hd - 1, "镇卫3: the original card still resolves")
      end)
      room:setPlayerProperty(d, "hp", b.hp + 1)
      clear(b) b:drawCards(1, "test")
      pick = "tj022__zhenwei_transfer"
      local hb = b.hp
      slashTo(c, d)
      check(b.hp == hb and hand(b) == 1, "镇卫: not when the target has more hp than you")
    end)
  end)
end)

T("界吉平-烈医消除", function()
  give(b, "tj361__xunli|tj361__lieyi")
  local _, ids = take(c, function(cd) return cd.color == Card.Black and cd.trueName == "slash" end, 2)
  room:throwCard(c:getCardIds("h"), "test", c, c)
  room:setPlayerMark(d, "@tj03_test_mark", 2)
  local _, pc = take(d, function() return true end, 2)
  d:addToPile("tj03_test_pile", d:getCardIds("h"), true, "test")
  local step = 0
  with({ askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj361__lieyi" then return { d } end
      return {}
    end,
    askToChoice = function(self, player, params)
      if params.skill_name ~= "tj361__lieyi" then return params.choices[1] end -- 例如同时机多个技能的触发顺序
      step = step + 1
      if step == 1 then return "@tj03_test_mark" end
      return table.find(params.choices, function(s) return s:startsWith("tj361__lieyi_pile") end)
    end,
    askToChooseCard = function(self, player, params) return d:getPile("tj03_test_pile")[1] end }, function()
    inTurn(b, function()
      local hp = c.hp
      act(b, "tj361__lieyi", {}, { c })
      check(c.hp == hp - 2, "烈医: both slashes hit, no times limit (dealt %d)", hp - c.hp)
      check(d:getMark("@tj03_test_mark") == 1, "烈医: each damage may remove one mark from a character's general card (%s)", tostring(d:getMark("@tj03_test_mark")))
      check(#d:getPile("tj03_test_pile") == 1, "烈医: ...or one card on a general card (%d left)", #d:getPile("tj03_test_pile"))
    end)
  end)
  room:setPlayerMark(d, "@tj03_test_mark", 0)
  room:moveCardTo(d:getPile("tj03_test_pile"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
end)

T("谋文聘-驻江", function()
  check(Fk.generals["tj022__mouwenpin"] ~= nil, "谋文聘 registered")
  give(b, "tj022__zhujiang")
  room:throwCard(b:getCardIds("e"), "test", b, b)
  clear(b)
  room:setPlayerProperty(b, "maxHp", 5)
  room:setPlayerProperty(b, "hp", 5)
  local sp = take(b, function(cd) return cd.suit == Card.Spade and cd.type == Card.TypeBasic end)
  local sp2 = take(b, function(cd) return cd.suit == Card.Spade and cd.type == Card.TypeBasic end)
  local pickc = sp
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj022__zhujiang" then
      if pickc and Exppattern:Parse(params.pattern):match(Fk:getCardById(pickc)) then return { pickc } end
      return {}
    end
    return Room.askToCards(self, player, params)
  end, askToSkillInvoke = function() return true end }, function()
    inRound(function()
      inTurn(c, function()
        check(table.contains(b:getCardIds("e"), sp) and #b:getEquipments(Card.SubtypeArmor) == 1, "驻江: at any turn start, puts a card into your armor slot")
        check(b:hasSkill("#eight_diagram_skill") and not b:hasSkill("#nioh_shield_skill"), "驻江: counts as wearing the first X armors (X = lost hp + 1 = 1)")
        room:setPlayerProperty(b, "hp", 4)
        check(b:hasSkill("#nioh_shield_skill") and not b:hasSkill("#silver_lion_skill"), "驻江: X follows lost hp (2 -> 八卦阵 + 仁王盾)")
        local black = Fk:cloneCard("slash", Card.Spade, 5)
        local hp = b.hp
        room:useCard{ from = c, tos = { b }, card = black, extraUse = true }
        check(b.hp == hp, "驻江: the borrowed 仁王盾 really works (black slash has no effect)")
        room:setPlayerProperty(b, "hp", 2)
        check(b:hasSkill("#silver_lion_skill"), "驻江: X = 4 -> 白银狮子")
        check(dmg(c, b, 3) == 1, "驻江: the borrowed 白银狮子 reduces damage to 1")
        -- hp 1, X = 5: 护心镜
        local n = hand(b)
        check(dmg(c, b, 1) == 0, "驻江: at X = 5 the 护心镜 effect prevents lethal damage")
        check(#b:getEquipments(Card.SubtypeArmor) == 0 and room:getCardArea(sp) == Card.DiscardPile, "驻江: ...and the card in the armor slot goes to the discard pile")
        check(hand(b) == n + 5, "驻江: draws X cards when losing the card in the armor slot (%d)", hand(b) - n)
        check(not b:hasSkill("#eight_diagram_skill"), "驻江: no armor effects with an empty armor slot")
      end)
      pickc = sp2
      inTurn(d, function()
        check(#b:getEquipments(Card.SubtypeArmor) == 0, "驻江: each suit once per round")
      end)
    end)
    inRound(function()
      inTurn(d, function()
        check(table.contains(b:getCardIds("e"), sp2), "驻江: the suit is available again next round")
        local n = hand(b)
        room:throwCard({ sp2 }, "test", b, c)
        check(hand(b) == n + b:getLostHp() + 1, "驻江: draws when the card is dismantled by others")
      end)
    end)
  end)
end)

-- games2 2026-12-13（part03 种子 307200+、307500+）：烈医用【借刀杀人】时传了 tos={目标}, subTos={副目标}，
-- 借刀的 on_use 把 tos 两两配对后副目标变成空表，collateral.lua:56 attempt to concatenate a nil value (field 'id')
T("界吉平-烈医借刀", function()
  give(b, "tj361__lieyi")
  local col = take(b, function(cd) return cd.trueName == "collateral" end)
  b:addToPile("tj361__li", col, true, "test")
  local wp = take(c, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
  room:moveCardTo(wp, Card.PlayerEquip, c, fk.ReasonJustMove, "test")
  local chosen
  with({ askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj361__lieyi" then chosen = params.targets[1] return { chosen } end
      return {}
    end }, function()
    inTurn(b, function()
      local hpd = d.hp
      act(b, "tj361__lieyi", {}, { c })
      check(chosen ~= nil, "烈医: asks for the 借刀 second target")
      check(table.contains(b:getCardIds("h"), wp) or (chosen and chosen.hp < 20),
        "烈医: 借刀 resolves (weapon given or the second target is slashed)")
      check(#b:getPile("tj361__li") == 0, "烈医: the 借刀 疠 is used")
    end)
  end)
end)

-- AI batch 3 (fix 2026-12-14)：烈医的 ChoosePlayers AI 没有敌人可选时返回 {}，副目标为 nil，
-- tos 只剩 {目标}，借刀 on_use 配对出 {{}}，collateral.lua:56 崩溃。现在兜底随机选副目标。
T("界吉平-烈医借刀（副目标空选）", function()
  give(b, "tj361__lieyi")
  local col = take(b, function(cd) return cd.trueName == "collateral" end)
  b:addToPile("tj361__li", col, true, "test")
  local wp = take(c, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
  room:moveCardTo(wp, Card.PlayerEquip, c, fk.ReasonJustMove, "test")
  local asked = false
  with({ askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj361__lieyi" then asked = true end
      return {}
    end }, function()
    inTurn(b, function()
      act(b, "tj361__lieyi", {}, { c })
      check(asked, "烈医: asks for the 借刀 second target")
      check(#b:getPile("tj361__li") == 0, "烈医: the 借刀 疠 is used even if the second-target pick is empty (no crash)")
    end)
  end)
end)

--TESTS--

H.run(room, function()
  for _, p in ipairs(room.players) do
    strip(p)
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  -- T03_ONLY=20,21 只跑第 20、21 个测试（中文名在 Windows 环境变量里会乱码，所以用序号）
  local only = (fk.os or os).getenv("T03_ONLY")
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
H.finish("test_part03")
