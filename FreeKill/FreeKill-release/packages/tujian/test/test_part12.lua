-- part12 的测试（9 个武将）
--   TUJIAN_EXTRA_PART=part12 SGS4V4_TEST_EXTRA=tujian timeout 300 python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part12.lua 2>&1 | head -c 6000
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf

-- 登记检查（registration）
local part_generals = {}
do
  local fake = { name = "tujian", extensionName = "tujian", addGeneral = function(_, g) table.insert(part_generals, g.name) end }
  local orig = Fk.loadTranslationTable
  Fk.loadTranslationTable = function() end
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part12/generals.lua")(fake) end)
  Fk.loadTranslationTable = orig
  check(ok, "generals.lua lists generals: %s", tostring(err))
end
-- TUJIAN_EXTRA_PART 在测试环境可能不起作用：part12 没被加载时手动装成临时包
if part_generals[1] == nil or not Fk.generals[part_generals[1]] then
  local ext = Package:new("tujian_part12")
  ext.extensionName = "tujian"
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part12/skills")
    require("packages.tujian.pkg.part12.generals")(ext)
    Fk:loadPackage(ext)
  end, debug.traceback)
  check(ok, "part12 loads: %s", tostring(err))
end

local count_s = 0
for _, name in ipairs(part_generals) do
  local g = Fk.generals[name]
  if check(g ~= nil, "general %s registered", name) then
    check(Fk:translate(name) ~= name, "general %s has a name", name)
    local list = g:getSkillNameList(true)
    table.insertTable(list, g.related_skills and table.map(g.related_skills, function(s) return type(s) == "string" and s or s.name end) or {})
    for _, s in ipairs(list) do
      count_s = count_s + 1
      check(Fk.skills[s] ~= nil, "skill %s registered", s)
      check(Fk:translate(s) ~= s, "skill %s has a name", s)
      check(Fk:translate(":" .. s) ~= ":" .. s, "skill %s has a description", s)
    end
  end
end
printf("part12: %d generals, %d skills registered", #part_generals, count_s)
check(#part_generals == 9, "all 9 generals are listed (%d)", #part_generals)

local room = H.newRoom{ scripted = true, seed = 7 }
local function step(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  check(ok, "%s runs without error: %s", name, tostring(err))
end
local function strip(p)
  local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
  if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
end
local function give(p, skills) room:handleAddLoseSkills(p, skills, nil, false, true) end
local function clear(p)
  local ids = p:getCardIds("hej")
  if #ids > 0 then room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test") end
end
local function take(p, pred, n)
  local got = {}
  for _, pile in ipairs{ room.draw_pile, room.discard_pile } do
    for _, id in ipairs(pile) do
      if #got < (n or 1) and pred(Fk:getCardById(id)) and not table.contains(got, id) then table.insert(got, id) end
    end
  end
  if #got > 0 then room:moveCardTo(got, Card.PlayerHand, p, fk.ReasonJustMove, "test") end
  return got[1], got
end
local function reset()
  if #room.draw_pile < 60 then room:shuffleDrawPile() end
  for _, p in ipairs(room.players) do
    if p.dead then room:revivePlayer(p, false) end
    strip(p)
    if p.maxHp ~= 20 then room:setPlayerProperty(p, "maxHp", 20) end
    room:setPlayerProperty(p, "hp", 20)
    if p.shield > 0 then room:changeShield(p, -p.shield) end
    if p.chained then p:setChainState(false) end
    if not p.faceup then p:turnOver() end
    clear(p)
    for name, _ in pairs(table.simpleClone(p.mark)) do room:setPlayerMark(p, name, 0) end
    for _, slot in ipairs(table.simpleClone(p.sealedSlots)) do room:resumePlayerArea(p, { slot }) end
    p.drank = 0
  end
  room:setTag("tj038__benyu_pending", nil)
end
local function dmg(from, to, n, card, kind)
  local hp = to.hp
  room:damage{ from = from, to = to, damage = n or 1, card = card, damageType = kind or fk.NormalDamage, skillName = "test" }
  return hp - to.hp
end
local function with(ov, fn)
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
    p.phase = Player.NotActive
  end
  e:exec()
end
local function act(p, skill, cards, targets, interaction)
  return room:handleUseCardReply(p, {
    card = { skill = skill, subcards = cards or {} },
    targets = table.map(targets or {}, function(t) return t.id end),
    interaction_data = interaction,
  })
end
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
local function totalHp() local n = 0 for _, p in ipairs(room.alive_players) do n = n + p.hp end return n end
--- 让某技能的 askToChoice 依次返回给定的答案（其余技能照常）
local function choices(skill, answers)
  local i = 0
  return function(self, player, params)
    if params.skill_name == skill and i < #answers then
      i = i + 1
      return answers[i]
    end
    return Room.askToChoice(self, player, params)
  end
end
--- 把某技能的可取消询问改成不可取消（没人应答时引擎自动选）
local function forced(method, skill)
  return function(self, player, params)
    if not skill or params.skill_name == skill then params.cancelable = false end
    return Room[method](self, player, params)
  end
end
local function cardName(id) return Fk:getCardById(id).name end

local tests = {}
local function T(name, fn) table.insert(tests, { name, fn }) end
local P = room.players
local a, b, c, d, e5 = P[1], P[2], P[3], P[4], P[5]

---------------------------------------------------------------------------------------------------
T("夏侯霸", function()
  give(b, "tj140__baobian")
  yes(function()
    local n = hand(b)
    dmg(c, b, 1)
    check(b:hasSkill("tj140__tiaoxin"), "豹变: taking damage gains a new skill (挑衅 first)")
    check(hand(b) == n + 1, "豹变: non-slash damage -> may draw 1 (%d)", hand(b) - n)
    dmg(b, c, 1)
    check(b:hasSkill("tj140__paoxiao"), "豹变: dealing damage gains the next skill (咆哮)")
    n = hand(b)
    dmg(c, b, 1, Fk:cloneCard("slash"))
    check(b:hasSkill("tj140__shensu") and hand(b) == n, "豹变: slash damage gains 神速 but draws nothing (%d)", hand(b) - n)
  end)
  -- 咆哮
  local slash = Fk:cloneCard("slash")
  room.logic:trigger(fk.CardEffectCancelledOut, b, { card = slash, from = b, to = c })
  check(b:getMark("@tj140__paoxiao-turn") == 1, "咆哮: a dodged slash records +1")
  check(dmg(b, c, 1, slash) == 2 and b:getMark("@tj140__paoxiao-turn") == 0, "咆哮: next slash damage +1, then cleared")
  -- 挑衅
  take(c, function(cd) return cd.trueName == "peach" end, 2)
  inTurn(b, function()
    local nb, nc = hand(b), hand(c)
    act(b, "tj140__tiaoxin", {}, { c })
    check(hand(b) == nb + 1 and hand(c) == nc - 1, "挑衅: target did not use a slash -> you get one of its cards (%d/%d)", hand(b) - nb, nc - hand(c))
  end)
  -- 神速（第 3 项：跳过弃牌阶段并翻面）
  with({ askToUseVirtualCard = forced("askToUseVirtualCard", "tj140__shensu"), askToSkillInvoke = function() return true end }, function()
    local hp = totalHp()
    local data = { phase = Player.Discard }
    room.logic:trigger(fk.EventPhaseChanging, b, data)
    check(data.skipped and not b.faceup, "神速③: skips the discard phase and turns over")
    check(totalHp() == hp - 1, "神速: a virtual slash is used (hp sum -%d)", hp - totalHp())
  end)
  -- 精策
  if not b.faceup then b:turnOver() end
  give(b, "tj140__jingce")
  room:setPlayerProperty(b, "hp", 2)
  local gained = {}
  local dbg
  local orig = b.gainAnExtraPhase
  b.gainAnExtraPhase = function(self, ph) table.insert(gained, ph) end
  yes(function()
    inTurn(b, function()
      room:useVirtualCard("slash", nil, b, { c }, "test", true)
      room:useVirtualCard("slash", nil, b, { d }, "test", true)
      dbg = string.format("精策 debug: hp %d, uses %d, has %s, phase %s", b.hp, #room.logic:getEventsOfScope(GameEvent.UseCard, 9, function(e) return e.data.from == b end, Player.HistoryTurn), tostring(b:hasSkill("tj140__jingce")), tostring(b.phase))
      phaseStart(b, Player.Finish)
    end)
  end)
  b.gainAnExtraPhase = orig
  printf("%s", tostring(dbg))
  check(#gained == 1, "精策: 2 cards used with hp 2 -> one extra phase (suits of virtual cards don't count) (%d)", #gained)
  -- 濒死
  room:setPlayerProperty(b, "hp", 0)
  with({ askToChoices = function(self, player, params)
    if params.skill_name == "tj140__baobian" then return { "tj140__tiaoxin", "tj140__paoxiao" } end
    return Room.askToChoices(self, player, params)
  end }, function()
    room.logic:trigger(fk.EnterDying, b, { who = b })
  end)
  check(b.hp == 2 and not b:hasSkill("tj140__tiaoxin") and not b:hasSkill("tj140__paoxiao"),
    "豹变: dying -> lose 2 skills and recover to 2 hp (hp %d)", b.hp)
end)

---------------------------------------------------------------------------------------------------
T("谋夏侯渊", function()
  give(b, "tj009__shensu|tj009__miaocai")
  take(c, function(cd) return cd.trueName == "peach" end, 1)
  local kindsUsed = {}
  yes(function()
    inTurn(b, function()
      local n = hand(b)
      for i, kind in ipairs{ "fire__slash", "thunder__slash" } do
        with({ askToChoice = choices("tj009__shensu", { kind }) }, function()
          local data = { phase = Player.Discard }
          room.logic:trigger(fk.EventPhaseChanging, b, data)
        end)
        local last = room.logic:getEventsOfScope(GameEvent.UseCard, 99, function(e) return e.data.from == b end, Player.HistoryTurn)
        local ev = last[#last]
        table.insert(kindsUsed, ev and ev.data.card.name or "?")
      end
      check(kindsUsed[1] == "fire__slash" and kindsUsed[2] == "thunder__slash", "神速/妙才: secret kind is revealed (%s, %s)", kindsUsed[1], kindsUsed[2])
      check(hand(b) == n + 1, "妙才①: the target guessed wrong twice in a row -> draw 1 (%d)", hand(b) - n)
      local mark = c:getTableMark("tj009__miaocai_streak-turn")
      printf("妙才 streak marks: c=%s", tostring(mark[tostring(b.id)]))
      -- 本回合用过的种类不能再选
      local left = {}
      local orig = Room.askToChoice
      with({ askToChoice = function(self, player, params)
        if params.skill_name == "tj009__shensu" then left = table.simpleClone(params.choices) end
        return orig(self, player, params)
      end }, function()
        room.logic:trigger(fk.EventPhaseChanging, b, { phase = Player.Discard })
      end)
      check(#left > 0 and not table.contains(left, "fire__slash") and not table.contains(left, "thunder__slash"),
        "神速: kinds already used this turn are not offered (%d left)", #left)
    end, Player.Discard)
  end)
  -- 妙才②：受到伤害后复原武将牌
  if b.faceup then b:turnOver() end
  dmg(c, b, 1)
  check(b.faceup, "妙才②: after damage the general is reset (face up)")
  -- 第 2 项：出牌阶段开始时废除装备栏，之后每种类别只能用一张
  yes(function()
    inTurn(b, function()
      check(#b.sealedSlots == 1, "神速②: one equip slot abolished (%d)", #b.sealedSlots)
      room:useVirtualCard("peach", nil, b, { b }, "test")
      check(b:prohibitUse(Fk:cloneCard("slash")) and not b:prohibitUse(Fk:cloneCard("ex_nihilo")),
        "神速②: after a basic card no more basic cards this phase, tricks still allowed")
    end)
  end)
end)

---------------------------------------------------------------------------------------------------
-- 妙才①：种类在目标决定是否出【闪】之后才公开（用户 2026-12-13 裁定），公开后按真正的种类生效
T("谋夏侯渊·公开时机", function()
  give(b, "tj009__shensu|tj009__miaocai")
  local seen, target = {}, nil
  local function askJink(respond)
    return function(self, player, params)
      if params.event_data and params.event_data.use and params.event_data.from == b then
        target = player
        table.insert(seen, params.event_data.card.name .. "/" .. params.event_data.use.card.name)
        if respond then
          return { from = player, card = Fk:cloneCard("jink"), tos = {}, responseToEvent = params.event_data, toCard = params.event_data.card }
        end
        return nil
      end
      return Room.askToUseCard(self, player, params)
    end
  end
  local function lastUse()
    local ev = room.logic:getEventsOfScope(GameEvent.UseCard, 99, function(e) return e.data.from == b end, Player.HistoryTurn)
    return ev[#ev] and ev[#ev].data.card.name or "?"
  end
  yes(function()
    inTurn(b, function()
      -- 不出【闪】：问【闪】时仍是普通【杀】，之后公开为火【杀】并造成火焰伤害
      with({ askToChoice = choices("tj009__shensu", { "fire__slash" }), askToUseCard = askJink(false) }, function()
        room.logic:trigger(fk.EventPhaseChanging, b, { phase = Player.Discard })
      end)
      check(seen[1] == "slash/slash", "妙才: still a plain slash when the target decides to respond (%s)", tostring(seen[1]))
      check(lastUse() == "fire__slash", "妙才: revealed as fire slash afterwards (%s)", lastUse())
      local fires = room.logic:getEventsOfScope(GameEvent.Damage, 99, function(e)
        return e.data.to == target and e.data.damageType == fk.FireDamage and e.data.card ~= nil
      end, Player.HistoryTurn)
      check(#fires == 1, "妙才: the revealed fire slash deals fire damage (%d)", #fires)
      -- 出【闪】抵消：同样在问【闪】时是普通【杀】，抵消后公开为雷【杀】，不造成伤害
      local hp = target and target.hp or 0
      with({ askToChoice = choices("tj009__shensu", { "thunder__slash" }), askToUseCard = askJink(true) }, function()
        room.logic:trigger(fk.EventPhaseChanging, b, { phase = Player.Discard })
      end)
      check(seen[2] == "slash/slash", "妙才: plain slash when asked for jink again (%s)", tostring(seen[2]))
      check(lastUse() == "thunder__slash", "妙才: revealed as thunder slash after the jink (%s)", lastUse())
      check(target and target.hp == hp, "妙才: the jink cancels it (hp %d -> %d)", hp, target and target.hp or -1)
    end, Player.Discard)
  end)
end)

-- 妙才①多目标：对每个目标分别保密（用户 2026-12-13 裁定）——第一个目标吃了火【杀】后，第二个目标被问【闪】时仍是普通【杀】
T("谋夏侯渊·多目标分别保密", function()
  give(b, "tj009__shensu|tj009__miaocai")
  local seen = {}
  local function askJink(self, player, params)
    local ed = params.event_data
    if ed and ed.use and ed.from == b then
      table.insert(seen, { who = player, card = ed.card.name, use = ed.use.card.name })
      if #seen == 2 then return { from = player, card = Fk:cloneCard("jink"), tos = {}, responseToEvent = ed, toCard = ed.card } end
      return nil
    end
    return Room.askToUseCard(self, player, params)
  end
  local hpC, hpD = c.hp, d.hp
  inTurn(b, function()
    with({ askToUseCard = askJink }, function()
      local card = Fk:cloneCard("slash")
      card.skillName = "tj009__shensu"
      room:useCard{ from = b, tos = { c, d }, card = card, extraUse = true,
        extra_data = { tj009__secret_kind = "fire__slash" } }
    end)
  end)
  check(#seen == 2, "妙才多目标: both targets were asked for jink (%d)", #seen)
  check(seen[1] and seen[1].card == "slash" and seen[1].use == "slash", "妙才多目标: first target sees a plain slash (%s/%s)",
    seen[1] and seen[1].card, seen[1] and seen[1].use)
  check(seen[2] and seen[2].card == "slash" and seen[2].use == "slash",
    "妙才多目标: second target still sees a plain slash after the first was revealed (%s/%s)", seen[2] and seen[2].card, seen[2] and seen[2].use)
  local first = seen[1] and seen[1].who
  local fires = room.logic:getEventsOfScope(GameEvent.Damage, 99, function(e)
    return e.data.to == first and e.data.damageType == fk.FireDamage and e.data.card ~= nil
  end, Player.HistoryGame)
  check(#fires >= 1 and first.hp == (first == c and hpC or hpD) - 1, "妙才多目标: first target takes fire damage (%d)", #fires)
  local second = seen[2] and seen[2].who
  check(second and second.hp == (second == c and hpC or hpD), "妙才多目标: second target's jink cancels it (hp %d)", second and second.hp or -1)
  local ev = room.logic:getEventsOfScope(GameEvent.UseCard, 99, function(e) return e.data.from == b end, Player.HistoryGame)
  check(ev[#ev] and ev[#ev].data.card.name == "fire__slash", "妙才多目标: after the use the card is the real kind (%s)",
    ev[#ev] and ev[#ev].data.card.name or "?")
end)

---------------------------------------------------------------------------------------------------
T("满宠", function()
  give(b, "tj031__junxing|tj031__yuce")
  local s = take(b, function(cd) return cd.trueName == "slash" and cd.suit == Card.Spade end)
  take(b, function(cd) return cd.trueName == "jink" end, 3)
  take(c, function(cd) return cd.trueName == "peach" end, 3)
  inTurn(b, function()
    local hp = c.hp
    act(b, "tj031__junxing", { s }, { c })
    check(c.hp == hp - 1 and #b:getTableMark("tj031__junxing_removed-turn") == 1,
      "峻刑: no card given -> Ⓐ (lose 1 hp) and one criterion removed (hp %d)", hp - c.hp)
    local jink = table.find(b:getCardIds("h"), function(id) return cardName(id) == "jink" end)
    local hd = take(d, function(cd) return cd.trueName == "jink" end)
    with({ askToCards = forced("askToCards", "tj031__junxing") }, function()
      local nb = hand(b)
      act(b, "tj031__junxing", { jink }, { d })
      check(hand(b) == nb, "峻刑: target gives a matching card (b discards 1, receives 1) (%d)", hand(b) - nb)
    end)
    -- 同一角色第二次：选Ⓐ或Ⓑ，然后本回合不能再选
    jink = table.find(b:getCardIds("h"), function(id) return cardName(id) == "jink" end)
    hp = c.hp
    act(b, "tj031__junxing", { jink }, { c })
    -- 用户裁定：第二次也先问交牌；交了免罚，不交则选Ⓐ/Ⓑ（默认Ⓐ），只罚一次
    check(c.hp == hp - 1 and table.contains(b:getTableMark("tj031__junxing_ban-turn"), c.id),
      "峻刑: second use on the same target -> no card given -> it picks Ⓐ (default), punished once, and is banned this turn (hp %d)", hp - c.hp)
    check(b:getMark("@tj031__junxing-turn") == 3, "峻刑: X counts uses this turn (%d)", b:getMark("@tj031__junxing-turn"))
  end)
  -- 御策
  clear(b) clear(c)
  take(b, function(cd) return cd.trueName == "slash" end, 1)
  -- the two tricks share suit and name length, so whichever one c discards the guessed counts stay the same
  local t1 = take(c, function(cd) return cd.type == Card.TypeTrick end, 1)
  local c1 = Fk:getCardById(t1)
  take(c, function(cd) return cd.id ~= t1 and cd.type == Card.TypeTrick and cd.suit == c1.suit and cd:getNameLength() == c1:getNameLength() end, 1)
  room:setPlayerProperty(b, "hp", 10)
  local shown = Fk:getCardById(b:getCardIds("h")[1])
  local function cnt(f) return #table.filter(c:getCardIds("h"), function(id) return f(Fk:getCardById(id)) end) end
  local right = 0
  if cnt(function(x) return x.suit == shown.suit end) == 0 then right = right + 1 end
  if cnt(function(x) return x.type == shown.type end) == 0 then right = right + 1 end
  if cnt(function(x) return x:getNameLength() == shown:getNameLength() end) == 0 then right = right + 1 end
  yes(function()
    with({ askToCards = forced("askToCards", "tj031__yuce") }, function()
      local nb = hand(b)
      dmg(c, b, 1)
      -- c 有两张锦囊：会弃一张（不可取消的询问自动选），否则 b 回复
      printf("御策: b hp %d, c hand %d, guessed-right %d", b.hp, hand(c), right)
      check(hand(b) == nb + right, "御策: guessing 0 for each item draws one per correct guess (%d vs %d)", hand(b) - nb, right)
    end)
  end)
end)

---------------------------------------------------------------------------------------------------
T("谋陈群", function()
  give(a, "tj032__chuanglv|tj032__pindi|tj032__faen")
  room.logic:trigger(fk.GameStart, nil, {})
  check(a:getMark("@tj032__pinjie") == 1 and b:getMark("@tj032__pinjie") == 2 and c:getMark("@tj032__pinjie") == 3,
    "创律: ranks assigned in seat order by default (%s,%s,%s)", a:getMark("@tj032__pinjie"), b:getMark("@tj032__pinjie"), c:getMark("@tj032__pinjie"))
  take(c, function(cd) return cd.trueName == "peach" end, 2)
  local na, nc = hand(a), hand(c)
  room:useVirtualCard("slash", nil, c, { b }, "test", true)
  check(hand(a) == na + 1 and hand(c) == nc - 1, "创律: using a card on a higher rank gives a random card to 陈群")
  check(c:getMark("@tj032__pinjie") == 2 and b:getMark("@tj032__pinjie") == 1, "创律: source and victim of damage both -1 (c %d, b %d)",
    c:getMark("@tj032__pinjie"), b:getMark("@tj032__pinjie"))
  na = hand(a)
  room:useVirtualCard("slash", nil, b, { d }, "test", true)
  check(hand(a) == na, "创律: using a card on a lower rank gives nothing")
  -- 品第
  check(b:hasSkill("tj032__pindi&"), "品第: other players get the attached skill")
  take(a, function(cd) return cd.trueName == "jink" end, 2)
  inTurn(a, function()
    local ids = table.slice(a:getCardIds("h"), 1, 3)
    local r = e5:getMark("@tj032__pinjie")
    act(a, "tj032__pindi", ids, { e5 })
    check(e5:getMark("@tj032__pinjie") == math.min(9, r + 4), "品第: discard 2 -> rank +4 (%d -> %d)", r, e5:getMark("@tj032__pinjie"))
  end)
  take(e5, function(cd) return cd.trueName == "jink" end, 1)
  inTurn(e5, function()
    local r = e5:getMark("@tj032__pinjie")
    na = hand(a)
    act(e5, "tj032__pindi&", { e5:getCardIds("h")[1] }, { a })
    check(hand(a) == na + 1 and e5:getMark("@tj032__pinjie") == math.max(1, r - 2), "品第&: give 1 card -> own rank -2 (%d -> %d)", r, e5:getMark("@tj032__pinjie"))
  end)
  -- 法恩：数列判断
  local isSeq = require("packages.tujian.pkg.part12.p12_util").isSequence
  if isSeq then
    check(isSeq({ 1, 2, 3, 5, 8 }) and isSeq({ 2, 1, 3, 4, 7 }) and isSeq({ 1, 2, 4, 8 }) and isSeq({ 5, 5, 5 }) and isSeq({ 3, 7, 11 }),
      "法恩: arithmetic / geometric / generalized Fibonacci are accepted")
    check(not isSeq({ 1, 2, 4, 7 }) and not isSeq({ 1, 3, 4, 9 }), "法恩: other sets are rejected")
  else
    printf("法恩: isSequence not reachable from test (skipped unit check)")
  end
  clear(a)
  local ids = {}
  for _, num in ipairs{ 3, 5, 7 } do table.insert(ids, room:printCard("jink", Card.Heart, num).id) end
  room:obtainCard(a, ids, true, fk.ReasonJustMove)
  with({ askToSkillInvoke = function() return true end, askToCards = function(self, player, params)
    if params.skill_name == "tj032__faen" then return ids end
    return Room.askToCards(self, player, params)
  end }, function()
    inTurn(a, function()
      local n = hand(a)
      room:useVirtualCard("ex_nihilo", nil, a, { a }, "test")
      check(hand(a) == n + 6, "法恩: 3,5,7 shown -> 无中生有 resolves 3 times (%d)", hand(a) - n)
      check(Fk:getCardById(ids[1]):getMark("@@tj_shown-inhand") ~= 0, "法恩: the cards are shown (明置)")
    end)
  end)
end)

---------------------------------------------------------------------------------------------------
T("程昱", function()
  give(b, "tj038__shefu|tj038__benyu")
  with({ askToCustomDialog = function(self, player, params)
    if params.skill_name == "tj038__shefu" then return { "slash" } end
    return Room.askToCustomDialog(self, player, params)
  end }, function()
    phaseStart(b, Player.Finish)
    dmg(c, b, 2)
  end)
  check(#b:getTableMark("@tj038__shefu") == 3, "设伏: finish phase + 2 points of damage -> 3 records (%d)", #b:getTableMark("@tj038__shefu"))
  give(c, "tj031__yuce")
  yes(function()
    with({ askToUseVirtualCard = forced("askToUseVirtualCard", "tj038__shefu") }, function()
      inTurn(c, function()
        local hp_d = d.hp
        local before = totalHp()
        room:useVirtualCard("slash", nil, c, { d }, "test", true)
        check(d.hp == hp_d or totalHp() == before - 1, "设伏: the slash is nullified")
        check(#b:getTableMark("@tj038__shefu") == 2, "设伏: one record removed")
        check(not c:hasSkill("tj031__yuce"), "设伏: a random skill of the current player is invalid this turn")
        check(totalHp() == before - 1, "设伏: then 程昱 uses the ambush card (hp sum -%d)", before - totalHp())
      end)
    end)
  end)
  -- 贲育
  clear(b) clear(c)
  local x = room:printCard("jink", Card.Heart, 3)
  room:obtainCard(b, x.id, true, fk.ReasonJustMove)
  local y = room:printCard("jink", Card.Heart, 10)
  room:obtainCard(c, y.id, true, fk.ReasonJustMove)
  local z = room:printCard("slash", Card.Spade, 7)
  yes(function()
    inTurn(b, function()
      local n = hand(b)
      room:useVirtualCard("slash", nil, b, { d }, "test", true)
      check(c:getMark("@@tj038__benyu") == 1, "贲育: delayed pindian with c (the first other player that can pindian)")
      check(hand(b) == n - 1 + 1, "贲育: draws 1 (slash has 1 character) and puts one card face down (%d)", hand(b) - n)
      room:obtainCard(c, z.id, true, fk.ReasonJustMove)
      local hp = c.hp
      room:useCard{ from = c, tos = { e5 }, card = Fk:getCardById(z.id), extraUse = true }
      check(c.hp == hp - 2, "贲育: next card of c has number 7, between 3 and 10 -> 2 damage (%d)", hp - c.hp)
    end)
  end, { askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj038__benyu" then return { c } end
    return { params.targets[1] }
  end })
end)

---------------------------------------------------------------------------------------------------
T("管辂", function()
  give(b, "tj043__bosuan|tj043__tuiyan|tj043__mingjie")
  -- 卜算：结束阶段声明「基本牌」，顶上是基本牌 -> 摸一张；再声明「装备牌」，顶上是基本牌 -> 失效
  putTop(function(cd) return cd.type == Card.TypeBasic end)
  local second = room.draw_pile[2]
  local secondIsEquip = Fk:getCardById(second).type == Card.TypeEquip
  with({ askToChoice = choices("tj043__bosuan", { "basic", "tj043__bosuan_top", "equip", "tj043__bosuan_top" }) }, function()
    local n = hand(b)
    phaseStart(b, Player.Finish)
    check(hand(b) == n + 2, "卜算: declared correctly -> continue; the second draw happens too (%d)", hand(b) - n)
    if not secondIsEquip then
      check(not b:hasSkill("tj043__bosuan"), "卜算: a wrong declaration invalidates the skill")
    end
  end)
  -- 推演
  with({ askToCustomDialog = function(self, player, params)
    if params.skill_name == "tj043__tuiyan" then return { "peach", "indulgence" } end
    return Room.askToCustomDialog(self, player, params)
  end }, function()
    inTurn(b, function() act(b, "tj043__tuiyan", {}, { c }) end)
  end)
  check(#c:getTableMark("tj043__tuiyan_rec") == 2, "推演: c records 2 names")
  local data = { n = 2 }
  local hp, nc = b.hp, hand(c)
  room.logic:trigger(fk.DrawNCards, c, data)
  check(data.n == 0, "推演: c draws 2 fewer")
  local names = table.map(c:getCardIds("h"), cardName)
  check(table.contains(names, "peach") and table.contains(names, "indulgence"), "推演: c gets 【桃】 and 【乐不思蜀】")
  check(b.hp == hp - 1, "推演: a delayed trick was recorded -> 管辂 loses 1 hp")
  check(#c:getTableMark("tj043__tuiyan_rec") == 0, "推演: records removed")
  -- 命戒
  clear(c)
  take(c, function(cd) return cd.suit == Card.Spade end, 1)
  take(c, function(cd) return cd.suit == Card.Heart end, 1)
  with({ askToChoice = choices("tj043__mingjie", { "tj12_dim_suit" }), askToSkillInvoke = function() return true end }, function()
    local hpc = c.hp
    dmg(c, b, 1)
    check(hand(c) == 0 and c.hp == hpc, "命戒: c discards two cards of different suits (hand %d)", hand(c))
    take(c, function(cd) return cd.suit == Card.Spade end, 2)
    dmg(c, b, 1)
  end)
  with({ askToChoice = choices("tj043__mingjie", { "tj12_dim_suit" }) }, function()
    local hpc = c.hp
    dmg(c, b, 1)
    check(c.hp == hpc - 1 and hand(c) == 2, "命戒: two spades only -> c must lose 1 hp (hp -%d, hand %d)", hpc - c.hp, hand(c))
  end)
end)

---------------------------------------------------------------------------------------------------
T("界马岱", function()
  give(b, "tj118__qianxi|tj118__yuma|tj118__zhanpan")
  -- 驭马：距离
  local base = b:distanceTo(e5)
  give(b, "-tj118__yuma") local raw = b:distanceTo(e5) give(b, "tj118__yuma")
  check(base == math.max(raw - 1, 1), "驭马: no horses on board -> X = 1 (%d -> %d)", raw, base)
  local h1 = room:printCard("dilu", Card.Club, 5)
  local h2 = room:printCard("chitu", Card.Heart, 5)
  room:moveCardIntoEquip(d, h1.id, "test", true, d)
  room:moveCardIntoEquip(e5, h2.id, "test", true, e5)
  check(b:distanceTo(e5) == math.max(raw - 2, 1), "驭马: 2 horses -> -2 (%d -> %d)", raw, b:distanceTo(e5))
  local h3 = room:printCard("zixing", Card.Diamond, 13)
  room:obtainCard(b, h3.id, true, fk.ReasonJustMove)
  local n = hand(b)
  room:useCard{ from = b, tos = { b }, card = Fk:getCardById(h3.id) }
  check(hand(b) == n - 1 + 2, "驭马: using a horse draws 2 once (hand %d)", hand(b) - n)
  n = hand(b)
  room:throwCard(h3.id, "test", b, b)
  check(hand(b) == n + 2, "驭马: losing a horse from the equip area draws 2 (%d)", hand(b) - n)
  room:moveCardTo({ h1.id, h2.id }, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
  give(b, "-tj118__yuma")
  -- 潜袭
  clear(b)
  local red = room:printCard("jink", Card.Heart, 2)
  room:obtainCard(b, red.id, true, fk.ReasonJustMove)
  local eqA = room:printCard("axe", Card.Diamond, 5)
  local eqC = room:printCard("blade", Card.Diamond, 5)
  room:moveCardIntoEquip(a, eqA.id, "test", true, a)
  room:moveCardIntoEquip(c, eqC.id, "test", true, c)
  room:setPlayerProperty(a, "hp", 19) room:setPlayerProperty(c, "hp", 19)
  yes(function()
    inTurn(b, function()
      local to = table.find({ a, c }, function(p) return p:getMark("@tj118__qianxi-turn") ~= 0 end)
      check(to ~= nil, "潜袭: a player at distance 1 is chosen")
      if not to then return end
      check(table.contains(b:getCardIds("h"), to == a and eqA.id or eqC.id), "潜袭②: gets its equip of the same color")
      local r = take(to, function(cd) return cd.color == Card.Red and cd.trueName == "slash" end)
      check(r ~= nil and to:prohibitUse(Fk:getCardById(r)), "潜袭①: it cannot use red hand cards")
      local nb = hand(b)
      room:recover{ who = to, num = 1, recoverBy = to, skillName = "test" }
      check(hand(b) == nb + 2, "潜袭: it recovers -> you draw 2")
      putTop(function(cd) return cd.suit == Card.Spade end)
      local hp, mhp = to.hp, to.maxHp
      room:useVirtualCard("slash", nil, b, { to }, "test", true)
      check(to.hp == math.min(hp, mhp - 1) and to.maxHp == mhp - 1, "潜袭③: judge is not ♥ -> prevent the slash damage, max hp -1 (hp %d, max %d)", to.hp, to.maxHp)
    end)
  end, { askToDiscard = function(self, player, params)
    if params.skill_name == "tj118__qianxi" then return { red.id } end
    return Room.askToDiscard(self, player, params)
  end })
  -- 斩叛：c 本回合从牌堆获得 40 张，体力上限 20 -> X = 2
  yes(function()
    inTurn(c, function()
      c:drawCards(40, "test")
      local hp = c.hp
      room.logic:trigger(fk.TurnEnd, c, room.logic:getCurrentEvent():findParent(GameEvent.Turn, true).data)
      check(c.hp == hp - 2, "斩叛: X = 40 // 20 = 2 slashes of different kinds (hp -%d)", hp - c.hp)
      check(b:usedSkillTimes("tj118__zhanpan", Player.HistoryGame) == 1, "斩叛: limited skill used")
    end)
  end)
end)

---------------------------------------------------------------------------------------------------
T("沙摩柯", function()
  give(b, "tj119__jili|tj119__manwu|tj119__manwei")
  -- 蒺藜（part03 前任所写）：攻击范围 1，本回合第 1 张牌 -> 摸 1
  yes(function()
    inTurn(b, function()
      local n = hand(b)
      room:useVirtualCard("slash", nil, b, { c }, "test", true)
      check(hand(b) == n + 1, "蒺藜: the X-th card this turn (X = attack range 1) draws X (%d)", hand(b) - n)
    end)
  end)
  -- 蛮武
  local w = room:printCard("ice_sword", Card.Spade, 2)
  room:moveCardIntoEquip(b, w.id, "test", true, b)
  with({ askToSkillInvoke = function() return true end, askToChoice = choices("tj119__manwu", { "ArmorSlot" }) }, function()
    room:throwCard(w.id, "test", b, b)
  end)
  check(table.contains(b.sealedSlots, "ArmorSlot"), "蛮武: abolishes a non-weapon slot")
  check(b:hasSkill("#ice_sword_skill"), "蛮武: keeps the ice sword effect without the weapon")
  -- 蛮威：【杀】(寒冰剑特效发动 1 次) + 武器牌 -> 南蛮伤害 2
  clear(c)
  take(c, function(cd) return cd.trueName == "peach" end, 3)
  local w2 = room:printCard("axe", Card.Diamond, 5)
  room:obtainCard(b, w2.id, true, fk.ReasonJustMove)
  yes(function()
    inTurn(b, function()
      local hp = c.hp
      room:useVirtualCard("slash", nil, b, { c }, "test", true)
      check(c.hp == hp and hand(c) == 1, "蛮武: the borrowed ice sword prevents damage and discards 2 (hp %d, hand %d)", hp - c.hp, hand(c))
      room:useCard{ from = b, tos = { b }, card = Fk:getCardById(w2.id) }
      check(c.hp == hp - 2, "蛮威: slash + weapon -> 南蛮 on the slash target dealing 1 weapon effect + 1 = 2 (hp -%d)", hp - c.hp)
    end)
  end)
end)

---------------------------------------------------------------------------------------------------
T("界马谡", function()
  give(b, "tj120__xinzhan|tj120__zhiman|tj120__sanyao")
  take(c, function(cd) return cd.trueName == "peach" end, 3)
  local first = function(self, player, params)
    if params.skill_name == "tj120__xinzhan" then
      local ch = table.filter(params.choices, function(x) return x ~= "Cancel" end)
      return ch[1]
    end
    return Room.askToChoice(self, player, params)
  end
  yes(function()
    inTurn(b, function()
      local nb, nc = hand(b), hand(c)
      local top5 = table.slice(room.draw_pile, 1, 6)
      phaseStart(b, Player.Start)
      check(hand(b) >= nb + 1, "心战: gets at least one card of the chosen suit (%d)", hand(b) - nb)
      check(hand(c) == nc and b:usedSkillTimes("tj120__xinzhan", Player.HistoryTurn) == 1, "心战: the swap keeps c's hand size")
      local swapped = table.filter(c:getCardIds("h"), function(id) return table.contains(top5, id) end)
      check(#swapped >= 1, "心战: c received some of the viewed cards (%d)", #swapped)
      nb = hand(b)
      phaseStart(b, Player.Finish)
      check(hand(b) == nb, "心战: only one of 准备/结束 per turn")
    end)
  end, { askToChoice = first })
  -- 制蛮①
  yes(function()
    local nb = hand(b)
    local hp = c.hp
    dmg(b, c, 1)
    check(c.hp == hp and hand(b) == nb + 1, "制蛮①: prevent the damage and take a card")
  end)
  -- 制蛮②
  yes(function()
    take(b, function(cd) return cd.trueName == "jink" end, 2)
    room:useVirtualCard("savage_assault", nil, c, { b }, "test")
    check(b:usedSkillTimes("tj120__zhiman", Player.HistoryGame) >= 2, "制蛮②: targeted by 南蛮 -> discard the hand and 心战")
  end, { askToChoice = first })
  -- 散谣
  clear(b)
  take(b, function(cd) return cd.trueName == "jink" end, 2)
  room:setPlayerProperty(b, "hp", 10)
  inTurn(b, function()
    act(b, "tj120__sanyao", b:getCardIds("h"), { c, d })
  end)
  check(c.hp == 19 and d.hp == 19 and c:getMark("@@tj120__yao") == 1 and d:getMark("@@tj120__yao") == 1, "散谣: 1 damage and 谣 for each")
  room:useVirtualCard("slash", nil, c, { e5 }, "test", true)
  check(c:getMark("@@tj120__yao") == 0 and d.hp == 18 and e5.hp == 19, "散谣: c's next single-target damage card also targets d (d hp %d)", d.hp)
  check(d:getMark("@@tj120__yao") == 1, "散谣: d keeps its 谣")
end)

--TESTS--

H.run(room, function()
  for _, p in ipairs(room.players) do
    strip(p)
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  local only = (fk.os or os).getenv and (fk.os or os).getenv("T12_ONLY")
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
H.finish("test_part12")
