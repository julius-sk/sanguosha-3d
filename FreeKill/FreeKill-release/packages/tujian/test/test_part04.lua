-- part04 的测试
--   TUJIAN_EXTRA_PART=part04 SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part04.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf

-- 登记检查（registration）：每个武将、每个技能都有名字和描述
local part_generals = {}
do
  local fake = { name = "tujian", extensionName = "tujian", addGeneral = function(_, g) table.insert(part_generals, g.name) end }
  local orig = Fk.loadTranslationTable
  Fk.loadTranslationTable = function() end
  local ok, err = pcall(function() (dofile "packages/tujian/pkg/part04/generals.lua")(fake) end)
  Fk.loadTranslationTable = orig
  check(ok, "generals.lua lists generals: %s", tostring(err))
end
-- init.lua 里的 TUJIAN_EXTRA_PART 在本测试环境不起作用（包加载时 os 已被沙箱化，没有 getenv），
-- 所以 part04 还没被加载时在这里手动装载成一个临时包。
if part_generals[1] == nil or not Fk.generals[part_generals[1]] then
  local ext = Package:new("tujian_part04")
  ext.extensionName = "tujian"
  local ok, err = xpcall(function()
    ext:loadSkillSkelsByPath("./packages/tujian/pkg/part04/skills")
    require("packages.tujian.pkg.part04.generals")(ext)
    Fk:loadPackage(ext)
  end, debug.traceback)
  check(ok, "part04 loads: %s", tostring(err))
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
printf("part04: %d generals, %d skills registered", #part_generals, count_s)


---------------------------------------------------------------------------------------------------
-- 行为测试（behaviour tests）用的工具
---------------------------------------------------------------------------------------------------
local function give(p, skills) room:handleAddLoseSkills(p, skills, nil, false, true) end
local function clear(p)
  local ids = p:getCardIds("hej")
  if #ids > 0 then room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test") end
end
--- 从牌堆/弃牌堆里找一张满足条件的牌交给 p
--- 找不够时再从其他角色的手牌、最后从 p 自己的手牌里找：测试之间牌会随机散到角色手里（如迅驰回合结束随机获得坐骑、
--- 摸金奖励），只查两个牌堆会让测试准备看运气（games 2026-12-13：赤兔在 b 手里导致谋马超 #28 失败）。
local function take(p, pred, n)
  local got = {}
  local function scan(list)
    for _, id in ipairs(list) do
      if #got < (n or 1) and not table.contains(got, id) and pred(Fk:getCardById(id)) then table.insert(got, id) end
    end
  end
  scan(room.draw_pile) scan(room.discard_pile)
  for _, q in ipairs(room.players) do
    if q ~= p then scan(q:getCardIds("h")) end
  end
  scan(p:getCardIds("h"))
  local moving = table.filter(got, function(id) return not table.contains(p:getCardIds("h"), id) end)
  if #moving > 0 then room:moveCardTo(moving, Card.PlayerHand, p, fk.ReasonJustMove, "test") end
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

T("界张飞", function()
  give(b, "tj100__paoxiao|tj100__tishen")
  inTurn(b, function()
    b:addCardUseHistory("slash", 3)
    check(b:canUseTo(Fk:cloneCard("slash"), e5), "咆哮: slashes have no times or distance limit")
    check(slashTo(b, c) == 1, "咆哮: first slash deals normal damage")
    check(slashTo(b, c) == 2, "咆哮: +1 damage from the second slash of the turn")
    clear(c)
    take(c, function(cd) return cd.name == "jink" end)
    local dis
    with({ askToUseCard = function(self, player, params) dis = params.event_data and params.event_data:isDisresponsive(player) end }, function()
      slashTo(b, c)
      check(dis == true, "咆哮: the third slash cannot be responded to")
      room:throwCard(c:getCardIds("e"), "test", c, c)
      local nioh = take(c, function(cd) return cd.name == "nioh_shield" end)
      check(nioh ~= nil, "(test setup) a 仁王盾 is in the deck")
      if nioh then
        room:useCard{ from = c, tos = { c }, card = Fk:getCardById(nioh) }
        local hp = c.hp
        room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Spade, 3), extraUse = true }
        check(c.hp == hp - 2, "咆哮: from the third slash on, armor is ignored (black slash through 仁王盾, dealt %d)", hp - c.hp)
        room:throwCard(c:getCardIds("e"), "test", c, c)
      end
    end)
  end)
  room:setPlayerProperty(b, "hp", 16)
  clear(b)
  yes(function()
    inTurn(b, function() end, Player.Start)
    check(b.hp == 20 and hand(b) == 4, "替身: recovers to max hp and draws as many cards (hp %d, hand %d)", b.hp, hand(b))
    room:setPlayerProperty(b, "hp", 18)
    inTurn(b, function() end, Player.Start)
    check(b.hp == 18, "替身: limited")
  end)
end)

T("袁胤", function()
  give(b, "tj354__moshou|tj354__yunjiu")
  room:setPlayerProperty(b, "maxHp", 3)
  room:setPlayerProperty(b, "hp", 3)
  yes(function()
    clear(b)
    local black = Fk:cloneCard("slash", Card.Spade, 5)
    local function hit() local n = hand(b) room:useCard{ from = c, tos = { b }, card = Fk:cloneCard("iron_chain", Card.Spade, 5) } return hand(b) - n end
    check(hit() == 3, "墨守: draws max-hp cards when targeted by a black card")
    check(hit() == 2 and hit() == 1, "墨守: one fewer each time")
    check(hit() == 3, "墨守: resets to max hp after drawing 1")
    local n = hand(b)
    room:useCard{ from = c, tos = { b }, card = Fk:cloneCard("iron_chain", Card.Heart, 5) }
    check(hand(b) == n, "墨守: not for red cards")
  end)
end)

T("曹芳", function()
  give(b, "tj071__zhimin")
  room:setPlayerProperty(b, "maxHp", 4)
  room:setPlayerProperty(b, "hp", 2)
  clear(b) clear(c) clear(d)
  local low = take(c, function(cd) return cd.number == 2 end)
  take(c, function(cd) return cd.number == 9 end)
  take(d, function(cd) return cd.number == 5 end)
  with({ askToChoosePlayers = function(self, player, params) return { c, d } end }, function()
    inRound(function()
      room.logic:trigger(fk.RoundStart, room.current, {})
      check(hand(b) == 2 and table.contains(b:getCardIds("h"), low), "置民: takes the lowest hand card of up to X other characters")
      if room.current ~= b then
        check(Fk:getCardById(low):getMark("@@tj071__zhimin-inhand") > 0, "置民: hand cards gained outside your turn are marked 民")
        room:throwCard({ low }, "test", b, b)
        check(hand(b) == 4, "置民: after losing a 民 card, draws up to max hp (%d)", hand(b))
      end
    end)
  end)
  -- 傀帝
  give(b, "tj071__guidi")
  room:setPlayerProperty(c, "kingdom", "wei")
  clear(b)
  local s1 = take(b, function(cd) return cd.name == "slash" end)
  local s2 = take(b, function(cd) return cd.name == "slash" and cd.id ~= s1 end)
  local jk = take(b, function(cd) return cd.name == "jink" end)
  local asked = {}
  with({ askToSkillInvoke = function() return true end,
    askToUseRealCard = function(self, player, params)
      table.insert(asked, table.simpleClone(params.pattern))
      if #asked == 1 then
        local use = { from = player, tos = { d }, card = Fk:getCardById(s1), extraUse = true }
        self:useCard(use)
        return use
      end
    end }, function()
    inTurn(c, function() dmg(c, d, 2) end)
  end)
  check(#asked == 2, "傀帝: at the end of another wei character's turn you may use up to X cards (X = damage dealt, asked %d times)", #asked)
  check(asked[2] and not table.contains(asked[2], s2) and table.contains(asked[2], jk), "傀帝: cards must have different names")
  asked = {}
  room:setPlayerProperty(c, "kingdom", "shu")
  with({ askToSkillInvoke = function() return true end, askToUseRealCard = function(self, player, params) table.insert(asked, 1) end }, function()
    inTurn(c, function() dmg(c, d, 1) end)
  end)
  check(#asked == 0, "傀帝: only for wei characters")
end)

T("庞凤衣", function()
  give(b, "tj174__yitong|tj174__peiniang")
  room:setPlayerMark(b, "@tj174__yitong", "log_spade")
  clear(b)
  inTurn(c, function()
    local s = take(c, function(cd) return cd.suit == Card.Spade and cd.trueName == "slash" end)
    room:useCard{ from = c, tos = { d }, card = Fk:getCardById(s), extraUse = true }
    local suits = {}
    for _, id in ipairs(b:getCardIds("h")) do table.insertIfNeed(suits, Fk:getCardById(id).suit) end
    check(hand(b) == 3 and #suits == 3 and not table.contains(suits, Card.Spade), "异瞳: gains one card of each other suit when a card of the chosen suit is first discarded after use")
    s = take(c, function(cd) return cd.suit == Card.Spade and cd.trueName == "slash" end)
    room:useCard{ from = c, tos = { d }, card = Fk:getCardById(s), extraUse = true }
    check(hand(b) == 3, "异瞳: once per turn")
  end)
  clear(b)
  local sp = take(b, function(cd) return cd.suit == Card.Spade and cd.name ~= "analeptic" end)
  local card = Fk.skills["tj174__peiniang"]:viewAs(b, { sp })
  check(card and card.name == "analeptic", "醅酿: a card of the chosen suit as analeptic")
  local ht = take(b, function(cd) return cd.suit == Card.Heart end)
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj174__peiniang" then return { sp } end
    return Room.askToCards(self, player, params)
  end }, function()
    room:setPlayerProperty(c, "hp", 1)
    dmg(nil, c, 3)
    check(not c.dead and c.hp == 1, "醅酿: uses an analeptic on a dying character, who recovers to 1 hp (hp %d)", c.hp)
  end)
end)

T("谋曹性", function()
  give(b, "tj331__liushi|tj331__anxian")
  clear(b) clear(c)
  c:drawCards(3, "test")
  local h1 = take(b, function(cd) return cd.suit == Card.Heart end)
  local h2 = take(b, function(cd) return cd.suit == Card.Heart end)
  inRound(function()
    inTurn(b, function()
      local hp = c.hp
      act(b, "tj331__liushi", { h1 }, { c })
      check(room.draw_pile[1] == h1 or c.hp == hp - 1, "流矢: puts a card on top of the pile")
      check(c.hp == hp - 1, "流矢: counts as using a slash on a character")
      check(not Fk.skills["tj331__liushi"]:cardFilter(b, h2, {}), "流矢: each suit once per round")
      local marked = table.filter(c:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj331__anxian-inhand") > 0 end)
      check(#marked == 2, "暗弦: two random hand cards of a slash target become 背置 (%d)", #marked)
      room:throwCard({ marked[1] }, "test", c, c)
      check(table.contains(b:getCardIds("h"), marked[1]), "暗弦: you gain 背置 cards that others discard")
    end)
    yes(function()
      inTurn(c, function()
        check(slashTo(c, b) == 0, "暗弦: reveal the user's 背置 cards to cancel a card targeting you")
        check(#table.filter(c:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj331__anxian-inhand") > 0 end) == 0, "暗弦: the cards are turned face up")
        check(slashTo(c, b) == 1, "暗弦: no cancel without 背置 cards")
      end)
    end)
  end)
end)

T("界黄盖", function()
  give(b, "tj189__kurou|tj189__zhaxiang")
  room:setPlayerProperty(b, "maxHp", 4)
  room:setPlayerProperty(b, "hp", 4)
  clear(b)
  inTurn(b, function()
    local mc = b:getMaxCards()
    act(b, "tj189__kurou")
    check(b.hp == 3 and b.maxHp == 5, "苦肉: lose 1 hp, +1 max hp (hp %d/%d)", b.hp, b.maxHp)
    check(b:getMaxCards() == mc - 1 + 1, "苦肉: hand limit +1 (limit follows hp, so %d -> %d)", mc, b:getMaxCards())
    check(hand(b) == 3, "诈降: draws 3 after losing 1 hp")
    check(not Fk.skills["tj189__kurou"]:canUse(b), "苦肉: once per play phase")
    local peach = take(b, function(cd) return cd.name == "peach" end)
    room:useCard{ from = b, tos = { b }, card = Fk:getCardById(peach) }
    check(Fk.skills["tj189__kurou"]:canUse(b), "苦肉: reset after you use a peach")
    room:setPlayerProperty(b, "hp", 2)
    -- X = ceil(3 / 2) = 2
    b:addCardUseHistory("slash", 2)
    check(b:canUseTo(Fk:cloneCard("slash"), e5), "诈降: the first X slashes of a turn have no distance / times limit")
    clear(c) take(c, function(cd) return cd.name == "jink" end)
    local dis
    with({ askToUseCard = function(self, player, params) dis = params.event_data and params.event_data:isDisresponsive(player) end }, function()
      slashTo(b, c)
      check(dis == true, "诈降: ...and cannot be responded to")
    end)
    local n = hand(b)
    room.logic:trigger(fk.TurnEnd, b, room.logic:getCurrentEvent():findParent(GameEvent.Turn, true).data)
    check(hand(b) == n + 2, "诈降: draws X cards at the end of the turn (%d)", hand(b) - n)
  end)
  inTurn(b, function()
    check(b.maxHp == 4 and b:getMark("@tj189__kurou") == 0, "苦肉: the bonus ends at the start of your next turn")
  end)
end)

T("杜夫人", function()
  give(b, "tj064__yise|tj064__shunshi")
  clear(b) clear(c)
  local red = take(b, function(cd) return cd.color == Card.Red end)
  local black = take(b, function(cd) return cd.color == Card.Black end)
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj064__yise" then return "tj064__yise_draw" end
    return Room.askToChoice(self, player, params)
  end }, function()
    room:obtainCard(c, red, false, fk.ReasonPrey, c, "test")
    check(hand(b) == 2, "异色: draws 1 when another gains your red card")
    room:obtainCard(c, black, false, fk.ReasonPrey, c, "test")
    check(c:getMark("@tj064__yise") == 1, "异色: black card -> marked")
    check(slashTo(d, c) == 2 and c:getMark("@tj064__yise") == 0, "异色: the next slash damage to that character is +1")
  end)
  clear(b)
  local give1 = take(b, function() return true end)
  with({ askToChooseCardsAndPlayers = function(self, player, params)
    if params.skill_name == "tj064__shunshi" and #player:getCardIds("h") > 0 then return { c }, { player:getCardIds("h")[1] } end
    return {}, {}
  end }, function()
    inTurn(d, function()
      dmg(d, b, 1)
      check(hand(b) == 0 and b:getMark("tj064__shunshi_draw") == 1, "顺世: after damage outside your turn, give a card to get the bonuses")
      check(d:distanceTo(b) == d:distanceTo(b, nil, true) or b:getMark("tj064__shunshi_dist") == 1, "顺世: distance +1 outside your turn")
    end)
    inTurn(b, function()
      local dd = { n = 2 }
      room.logic:trigger(fk.DrawNCards, b, dd)
      check(dd.n == 3, "顺世: next draw phase +1 card")
    end, Player.Draw)
    inTurn(b, function()
      b:addCardUseHistory("slash", 1)
      check(b:canUse(Fk:cloneCard("slash")), "顺世: next play phase slash limit +1")
    end)
  end)
end)

T("界张昭张纮", function()
  give(b, "tj206__zhijian|tj206__guzheng")
  clear(b) clear(c)
  room:throwCard(c:getCardIds("e"), "test", c, c)
  local eq = take(b, function(cd) return cd.type == Card.TypeEquip end)
  inTurn(b, function()
    act(b, "tj206__zhijian", { eq }, { c })
    check(table.contains(c:getCardIds("e"), eq), "直谏: puts an equip card into another character's equip area")
    check(b:getMark("@tj02__yinyangfish") == 1 and b:hasSkill("tj02__yinyangfish&", true), "直谏: ...and gains a yin-yang fish (shared part02 mechanism)")
  end)
  room:setPlayerProperty(c, "kingdom", b.kingdom)
  yes(function()
    inTurn(c, function()
      clear(c)
      local e2 = take(c, function(cd) return cd.type == Card.TypeEquip end)
      room:useCard{ from = c, tos = { c }, card = Fk:getCardById(e2) }
      check(hand(c) == 1, "直谏: a same-kingdom character using an equip card in the play phase draws 1")
    end)
  end)
  -- 固政
  clear(b) clear(c)
  c:drawCards(3, "test")
  local ids = table.simpleClone(c:getCardIds("h"))
  with({ askToSkillInvoke = function() return true end,
    askToChooseCardsAndChoice = function(self, player, params) return { params.cards[1] }, "tj206__guzheng_yes" end }, function()
    inRound(function()
      room:throwCard(ids, "test", c, c)
      check(hand(c) == 1 and hand(b) == 2, "固政: the discarder gets one card back and you may take the rest (c %d, b %d)", hand(c), hand(b))
      check(table.contains(b:getTableMark("tj206__guzheng-round"), c.id), "固政: the target is recorded for 直谏 this round")
      -- 直谏③：弃牌阶段弃置的牌为自己和固政过的角色蓄谋
      local got
      with({ askToYiji = function(self, player, params)
        got = params
        local ret = {}
        ret[c.id] = { params.cards[1] }
        return ret
      end }, function()
        inTurn(b, function()
          local d1 = b:getCardIds("h")[1]
          room:throwCard({ d1 }, "phase_discard", b, b)
          room.logic:trigger(fk.EventPhaseEnd, b, room.logic:getCurrentEvent():findParent(GameEvent.Phase, true).data)
          check(got ~= nil and table.contains(got.targets, c) and table.contains(got.targets, b), "直谏: at the end of your discard phase, may premeditate the discarded cards for you and 固政 targets")
          check(#c:getCardIds("j") == 1, "直谏: the card is premeditated (in the judge area, %d)", #c:getCardIds("j"))
        end, Player.Discard)
      end)
    end)
  end)
  room:moveCardTo(c:getCardIds("j"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
end)

T("威公孙瓒", function()
  give(b, "tj296__juxi|tj296__zhuitao")
  clear(b) clear(c)
  inTurn(b, function()
    local sk = Fk.skills["tj296__juxi"]
    check(sk:enabledAtPlay(b), "举袭: usable with no usable damage card in hand")
    local hp = c.hp
    act(b, "tj296__juxi", {}, { c }, "slash")
    check(c.hp == hp - 1, "举袭: counts as using a damage card (slash)")
    check(not sk:enabledAtPlay(b), "举袭: once per play phase")
    local s = take(c, function(cd) return cd.name == "slash" end)
    room:throwCard({ s }, "test", c, c)
    check(sk:enabledAtPlay(b), "举袭: reset when a card of that name enters the discard pile this turn")
    take(b, function(cd) return cd.name == "slash" end)
    b:setSkillUseHistory("tj296__juxi", 0, Player.HistoryPhase)
    b:setCardUseHistory("slash", 0, Player.HistoryPhase)
    check(not sk:enabledAtPlay(b), "举袭: not with a usable damage card in hand")
  end)
  clear(b) clear(c)
  c:drawCards(3, "test")
  with({ askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj296__zhuitao" then return { c } end
      return {}
    end,
    askToChooseCards = function(self, player, params) return { params.target:getCardIds("he")[1] } end }, function()
    inTurn(b, function()
      room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("iron_chain", Card.Spade, 3) }
      check(b:getMark("@@tj296__zhuitao") == 1, "追讨: a black card starts the combo")
      local n = hand(b)
      room:useCard{ from = b, tos = { d }, card = Fk:cloneCard("slash", Card.Heart, 3), extraUse = true }
      check(hand(b) == n + 2 and b:distanceTo(c) == 1, "追讨: black card + damage card -> choose a character, draw 2, distance to it is 1")
      local hc = hand(c)
      room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Heart, 3), extraUse = true }
      check(hand(c) == hc - 1, "追讨: after using a damage card on it, may discard one of its cards")
    end)
  end)
end)

T("马云騄", function()
  give(b, "tj145__fengpo|tj145__huanjun")
  clear(b) clear(c)
  room:throwCard(c:getCardIds("e"), "test", c, c)
  take(c, function(cd) return cd.suit == Card.Heart end, 2)
  local pick
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj145__fengpo" then
      return table.find(params.choices, function(s) return s:startsWith(pick) end) or "Cancel"
    end
    return params.choices[1]
  end }, function()
    inTurn(b, function()
      pick = "tj145__fengpo_draw"
      local hp = c.hp
      room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Heart, 3), extraUse = true }
      check(hand(b) == 2 and c.hp == hp - 3, "凤魄2: draws X and the card deals +X damage (X = target's cards of that suit = 2; hand %d, dealt %d)", hand(b), hp - c.hp)
      pick = "tj145__fengpo_recast"
      with({ askToCards = function(self, player, params)
        if params.skill_name == "tj145__fengpo" then return { player:getCardIds("h")[1], player:getCardIds("h")[2] } end
        return Room.askToCards(self, player, params)
      end }, function()
        hp = c.hp
        room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Heart, 3), extraUse = true }
        check(hand(b) == 2 and c.hp == hp - 3, "凤魄1: recasts X cards and the card resolves X more times (dealt %d)", hp - c.hp)
      end)
      hp = c.hp
      room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Heart, 3), extraUse = true }
      check(c.hp == hp - 1, "凤魄: twice per turn")
    end)
  end)
  -- 唤君
  with({ askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj145__huanjun" and table.contains(params.targets, d) then return { d } end
    return {}
  end, askToChoice = function(self, player, params) return params.choices[1] end }, function()
    local dist = b:distanceTo(e5)
    dmg(c, b, 1)
    check(b:distanceTo(e5) == math.max(1, dist - 1), "唤君: distance to others -1 after you take damage")
    local sk = table.find({ "longhun", "tieqi", "ex__tieji", "qianxi" }, function(s) return d:hasSkill(s, true) end)
    check(sk ~= nil, "唤君: a character not chosen before gets one of the skills (%s)", tostring(sk))
    inTurn(c, function() end)
    check(sk and d:hasSkill(sk, true), "唤君: kept through other characters' turns")
    inTurn(d, function() end)
    check(sk and not d:hasSkill(sk, true), "唤君: lost at the end of its next turn")
    dmg(c, b, 1)
    check(not table.find({ "longhun", "tieqi", "ex__tieji", "qianxi" }, function(s) return d:hasSkill(s, true) end), "唤君: the same character cannot be chosen again")
  end)
end)

T("乐蔡文姬", function()
  give(b, "tj285__shuangjia|tj285__beifen")
  clear(b)
  b:drawCards(2, "test")
  room.logic:trigger(fk.GameStart, nil, nil)
  local hj = table.filter(b:getCardIds("h"), function(i) return Fk:getCardById(i):getMark("@@tj285__shuangjia-inhand") > 0 end)
  check(#hj == 2, "霜笳: the starting hand is marked 胡笳")
  local other = table.find(room.alive_players, function(p) return p ~= b end)
  local base = other:distanceTo(b)
  room:setPlayerMark(b, "@tj285__shuangjia", 0)
  local d0 = other:distanceTo(b)
  room:setPlayerMark(b, "@tj285__shuangjia", 2)
  check(other:distanceTo(b) == d0 + 2, "霜笳: others' distance to you +1 per 胡笳")
  local suit = Fk:getCardById(hj[2]).suit
  room:throwCard({ hj[1] }, "test", b, b)
  local suits = {}
  for _, id in ipairs(b:getCardIds("h")) do if id ~= hj[2] then table.insertIfNeed(suits, Fk:getCardById(id).suit) end end
  check(hand(b) == 4 and not table.contains(suits, suit), "悲愤: after losing a 胡笳, gains one card of each suit not among the 胡笳 in hand (hand %d)", hand(b))
  inTurn(b, function()
    b:addCardUseHistory("slash", 2)
    check(b:canUseTo(Fk:cloneCard("slash"), e5), "悲愤: no distance / times limit while 胡笳 are fewer than other hand cards")
  end)
  clear(b)
  inTurn(b, function()
    check(b:getMark("tj285__shuangjia_draw-turn") == 1, "霜笳: a turn starting without 胡笳 marks the cards of this draw phase")
  end)
end)

T("顾雍", function()
  give(b, "tj221__shenxing|tj221__jucai")
  clear(b)
  inTurn(b, function()
    act(b, "tj221__shenxing", {}, {})
    check(hand(b) == 2, "慎行: first use discards 0 and draws 2")
    clear(b)
    local h = take(b, function(cd) return cd.suit == Card.Heart end)
    act(b, "tj221__shenxing", { h }, {})
    check(hand(b) == 2, "慎行: second use discards 1 and draws 2")
    check(c:prohibitUse(Fk:cloneCard("slash", Card.Heart, 2)) and not c:prohibitUse(Fk:cloneCard("slash", Card.Spade, 2)), "慎行: same-suit discard -> nobody can use that suit this turn")
    b:addCardUseHistory("slash", 2)
    check(b:canUseTo(Fk:cloneCard("slash", Card.Spade, 2), e5), "慎行: your next card this turn has no distance / times limit")
  end)
  check(not c:prohibitUse(Fk:cloneCard("slash", Card.Heart, 2)), "慎行: only this turn")
  -- 举才
  check(c:hasSkill("tj221__jucai_active&", true), "举才: other characters get the attached skill")
  clear(b) clear(c)
  room:throwCard(b:getCardIds("e"), "test", b, b)
  local eq = take(c, function(cd) return cd.type == Card.TypeEquip and cd.sub_type == Card.SubtypeWeapon end)
  with({ askToUseRealCard = function(self, player, params)
    local use = { from = player, tos = { player }, card = Fk:getCardById(params.pattern[1]) }
    self:useCard(use)
    return use
  end }, function()
    inTurn(c, function()
      local r = c:getAttackRange()
      act(c, "tj221__jucai_active&", { eq }, { b })
      check(table.contains(b:getCardIds("e"), eq), "举才: gives a card, which Gu Yong may use")
      check(c:getAttackRange() == r + 1, "举才: the giver's attack range +X this turn (X = Gu Yong's equips)")
      check(b.shield == 1 and c.shield == 1, "举才: an equip card -> 1 shield each")
      check(not Fk.skills["tj221__jucai_active&"]:canUse(c), "举才: once per play phase")
    end)
  end)
  room:changeShield(b, -b.shield) room:changeShield(c, -c.shield)
end)

T("谋乐进", function()
  give(b, "tj019__xiaoguo|tj019__xieyu")
  clear(b) clear(c)
  room:throwCard(c:getCardIds("e"), "test", c, c)
  local r = take(b, function(cd) return cd.color == Card.Red end)
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj019__xiaoguo" then return { player:getCardIds("h")[1] } end
    return Room.askToCards(self, player, params)
  end, askToSkillInvoke = function() return true end }, function()
    inTurn(c, function()
      local hp = c.hp
      phaseStart(c, Player.Finish)
      check(hand(b) == 1 and not table.contains(b:getCardIds("h"), r), "骁果: recasts a card at another's finish phase")
      check(c.hp == hp - 1, "骁果: 1 damage unless it discards an equip card")
      check(#c.sealedSlots == 1, "骁果: and may abort one of its equip slots at random (%d)", #c.sealedSlots)
    end)
    clear(b) clear(c)
    local r2 = take(b, function(cd) return cd.color == Card.Red end)
    local eq = take(c, function(cd) return cd.type == Card.TypeEquip and cd.color == Card.Red end)
    with({ askToDiscard = function(self, player, params)
      if params.skill_name == "tj019__xiaoguo" then self:throwCard({ eq }, "tj019__xiaoguo", player, player) return { eq } end
      return Room.askToDiscard(self, player, params)
    end }, function()
      inTurn(c, function()
        local hp = c.hp
        phaseStart(c, Player.Finish)
        check(c.hp == hp and hand(b) == 2, "骁果: no damage when it discards an equip card; same color -> you draw 1 more (hand %d)", hand(b))
      end)
    end)
  end)
  -- 协御
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj019__xieyu" then
      if player == b then return table.find(params.choices, function(s) return s ~= "Cancel" end) end
      return "tj019__xieyu_shield"
    end
    return params.choices[1]
  end }, function()
    inTurn(d, function()
      local target = b:getNextAlive()
      dmg(d, target, 1)
      check(#b.sealedSlots == 1 and target.shield == 1, "协御: abort one of your equip slots, the damaged character within distance 2 gains 1 shield")
      check(not b:hasSkill("tj019__xiaoguo"), "协御: 骁果 is disabled this turn")
      dmg(d, target, 1)
      check(#b.sealedSlots == 1, "协御: once per turn")
      room:changeShield(target, -target.shield)
    end)
    check(b:hasSkill("tj019__xiaoguo"), "协御: 骁果 works again next turn")
  end)
end)

T("族吴苋", function()
  give(b, "tj156__yirong|tj156__guixiang|tj156__muyin")
  room:setPlayerProperty(b, "maxHp", 3)
  room:setPlayerProperty(b, "hp", 3)
  clear(b)
  inTurn(b, function()
    local mc = b:getMaxCards()
    act(b, "tj156__yirong", {}, {})
    check(hand(b) == mc and b:getMaxCards() == mc - 1, "移荣: draws up to the hand limit, then hand limit -1")
    check(b:getMark("@@tj156__yirong_target-phase") == 1, "移荣: the next red card this phase may have one more target")
    local over = b:getHandcardNum() - b:getMaxCards()
    local ids = table.slice(b:getCardIds("h"), 1, over + 1)
    act(b, "tj156__yirong", ids, {})
    check(hand(b) == mc - 1 and b:getMaxCards() == mc, "移荣: discards down to the hand limit, then hand limit +1")
    local hp = c.hp
    room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Heart, 3), extraUse = true }
    check(c.hp == hp - 2, "移荣: the next red card this phase deals +1 damage")
    check(not Fk.skills["tj156__yirong"]:canUse(b), "移荣: twice per play phase")
  end)
  -- 贵相：手牌上限 X=3 → 第 4 个非出牌阶段改为出牌阶段
  room:setPlayerMark(b, MarkEnum.AddMaxCards, 0)
  room:setPlayerMark(b, MarkEnum.MinusMaxCards, 0)
  inTurn(b, function()
    for _, ph in ipairs{ Player.Judge, Player.Draw } do
      local pe = GameEvent.Phase:create(PhaseData:new{ who = b, reason = "game_rule", phase = ph })
      pe.main = function() end
      pe:exec()
    end
    local pd = PhaseData:new{ who = b, reason = "game_rule", phase = Player.Play }
    room.logic:trigger(fk.EventPhaseChanging, b, pd)
    check(pd.phase == Player.Play, "贵相: a play phase is left alone")
    pd = PhaseData:new{ who = b, reason = "game_rule", phase = Player.Discard }
    room.logic:trigger(fk.EventPhaseChanging, b, pd)
    check(pd.phase == Player.Play, "贵相: the (X+1)th non-play phase (X = hand limit 3; here the discard phase) becomes an extra play phase")
    pd = PhaseData:new{ who = b, reason = "game_rule", phase = Player.Finish }
    room.logic:trigger(fk.EventPhaseChanging, b, pd)
    check(pd.phase == Player.Finish, "贵相: only that one phase")
  end, Player.Start)
  -- 穆荫
  room:setPlayerProperty(b, "hp", 1)
  yes(function()
    inTurn(b, function()
      check(b:getMark("@tj02__yinyangfish") == 1, "穆荫: a same-family character (yourself) whose hand limit is not the highest gets a yin-yang fish")
    end)
    check(#table.filter(b:getCardIds("h"), function(i) local cd = Fk:getCardById(i) return cd.suit == Card.Heart and cd.type == Card.TypeBasic end) >= 1, "穆荫: and gets a heart basic card at the end of its turn")
  end)
end)

T("谋留赞", function()
  give(b, "tj241__fenyin|tj241__liji")
  clear(b) clear(c)
  inTurn(b, function()
    local s1 = take(c, function(cd) return cd.suit == Card.Spade end)
    local s2 = take(c, function(cd) return cd.suit == Card.Spade end)
    local h1 = take(c, function(cd) return cd.suit == Card.Heart end)
    room:throwCard({ s1 }, "test", c, c)
    check(hand(b) == 1, "奋音: in your turn, draws 1 when a card of a new suit enters the discard pile")
    room:throwCard({ s2 }, "test", c, c)
    check(hand(b) == 1, "奋音: not for a suit already seen this turn")
    room:throwCard({ h1 }, "test", c, c)
    check(hand(b) == 2, "奋音: another suit works")
    check(not Fk.skills["tj241__liji"]:canUse(b), "力激: zero uses at first")
    local n = #room.alive_players < 5 and 4 or 8
    c:drawCards(n, "test")
    room:throwCard(c:getCardIds("h"), "test", c, c)
    check(Fk.skills["tj241__liji"]:canUse(b), "力激: +1 use each time the cards discarded this turn reach a multiple of %d", n)
    local hp = c.hp
    act(b, "tj241__liji", { b:getCardIds("h")[1] }, { c })
    check(c.hp == hp - 1, "力激: discard a card to deal 1 damage")
  end)
  clear(b)
  inTurn(c, function()
    local s1 = take(c, function(cd) return cd.suit == Card.Spade end)
    room:throwCard({ s1 }, "test", c, c)
    local n = hand(b)
    room:setPlayerMark(b, "@tj241__fenyin-turn", 0)
    local s1b = take(c, function(cd) return cd.suit == Card.Spade end)
    room:throwCard({ s1b }, "test", c, c)
    check(hand(b) == n, "奋音: outside your turn, others' cards do not count")
    local m = take(b, function(cd) return cd.suit == Card.Club end)
    room:throwCard({ m }, "test", b, b)
    check(hand(b) == n + 1, "奋音: outside your turn, your own card of a new suit draws 1")
  end)
end)

T("武陆逊", function()
  give(b, "tj197__xiongmu|tj197__zhangcai|tj197__ruxian")
  clear(b)
  b:drawCards(2, "test")
  local discard = table.simpleClone(b:getCardIds("h"))
  with({ askToDiscard = function(self, player, params)
    if params.skill_name == "tj197__xiongmu" then return discard end
    return Room.askToDiscard(self, player, params)
  end }, function()
    inRound(function()
      room.logic:trigger(fk.RoundStart, room.current, {})
      check(hand(b) == 2 and table.every(b:getCardIds("h"), function(i) return Fk:getCardById(i).number == 8 end), "雄幕: discard any cards and draw as many; they count as number 8 this round")
      check(b:getMaxCards() == b.hp, "雄幕: (hand limit itself unchanged)")
      local eight = b:getCardIds("h")[1]
      with({ askToResponse = function(self, player, params)
        return { from = player, card = Fk:getCardById(eight) }
      end }, function()
        inTurn(c, function()
          check(dmg(c, b, 2) == 1, "雄幕: play a number-8 card to reduce the first damage of the turn by 1")
          check(dmg(c, b, 2) == 2, "雄幕: only the first damage each turn")
        end)
      end)
    end)
  end)
  -- 彰才
  clear(b)
  local k1 = take(b, function(cd) return cd.number == 5 and cd.type == Card.TypeBasic end)
  local k2 = take(b, function(cd) return cd.number == 5 and cd.type ~= Card.TypeBasic end)
  for _, p in ipairs(room.alive_players) do p:setChainState(false) end
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj197__zhangcai" then return { k1, k2 } end
    return Room.askToCards(self, player, params)
  end, askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj197__zhangcai" then return { c, d } end
    return {}
  end }, function()
    room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("iron_chain", Card.Spade, 5) }
    check(hand(b) == 4, "彰才: show cards with the same number, draw X (X = types among them = 2)")
    check(c.chained and d.chained, "彰才: and may chain X characters")
  end)
  for _, p in ipairs(room.alive_players) do p:setChainState(false) end
  inTurn(b, function()
    act(b, "tj197__ruxian")
    check(b:getMark("@@tj197__ruxian") == 1 and not Fk.skills["tj197__ruxian"]:canUse(b), "儒贤: limited; marks 彰才 as 'any cards'")
  end)
  inTurn(b, function()
    check(b:getMark("@@tj197__ruxian") == 0, "儒贤: until the start of your next turn")
  end)
  -- 彰才每回合限20次（用户裁定 2026-12-14）：第21次不再询问，下回合重置
  clear(b)
  local k = take(b, function(cd) return cd.number == 5 end)
  local asked = 0
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj197__zhangcai" then asked = asked + 1 return { k } end
    return Room.askToCards(self, player, params)
  end, askToChoosePlayers = function(self, player, params)
    return {}
  end }, function()
    local function chain() room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("iron_chain", Card.Spade, 5) } end
    inTurn(b, function()
      for _ = 1, 21 do chain() end
      check(asked == 20 and b:usedSkillTimes("tj197__zhangcai", Player.HistoryTurn) == 20,
        "彰才: at most 20 times per turn, the 21st is not offered (asked %d)", asked)
    end)
    inTurn(b, function()
      chain()
      check(asked == 21, "彰才: the limit resets next turn (asked %d)", asked)
    end)
  end)
  b:setChainState(false)
end)

T("乐小乔", function()
  give(b, "tj202__qiqin|tj202__weiwan")
  clear(b) clear(c)
  b:drawCards(2, "test")
  room.logic:trigger(fk.GameStart, nil, nil)
  local qin = table.simpleClone(b:getCardIds("h"))
  check(#table.filter(qin, function(i) return Fk:getCardById(i):getMark("@@tj202__qiqin-inhand") > 0 end) == 2, "绮琴: the starting hand is marked 琴")
  b:drawCards(b.hp, "test")
  with({ askToDiscard = function(self, player, params) return {} end }, function()
    local n = hand(b)
    inTurn(b, function() room:askToDiscard(b, { min_num = math.max(0, hand(b) - b:getMaxCards()), max_num = 99, include_equip = false, skill_name = "phase_discard", cancelable = false }) end, Player.Discard)
  end)
  -- 媦婉
  clear(c)
  room:throwCard(c:getCardIds("e"), "test", c, c)
  local qsuit = Fk:getCardById(qin[1]).suit
  local osuit = table.find({ Card.Spade, Card.Heart, Card.Club, Card.Diamond }, function(s) return s ~= qsuit end)
  take(c, function(cd) return cd.suit == osuit end)
  take(c, function(cd) return cd.suit == qsuit end)
  inTurn(b, function()
    local hp = c.hp
    act(b, "tj202__weiwan", { qin[1] }, { c })
    check(hand(c) == 1 and c.hp == hp - 1, "媦婉: discard a 琴, take one card per differing suit; exactly 1 -> the target loses 1 hp (hand %d, lost %d)", hand(c), hp - c.hp)
    hp = c.hp
    room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash"), extraUse = true }
    check(c.hp == hp - 2, "媦婉: 1 card -> cards you use on it this turn resolve one extra time")
    check(not Fk.skills["tj202__weiwan"]:canUse(b), "媦婉: once per play phase")
  end)
  inTurn(b, function()
    check(table.contains(b:getCardIds("h"), qin[1]), "绮琴: at your start phase you get back all 琴 in the discard pile")
  end, Player.Start)
end)

T("谋曹洪", function()
  give(b, "tj021__yingjia|tj021__tanbao")
  room:throwCard(b:getCardIds("e"), "test", b, b)
  clear(b)
  inTurn(b, function()
    local w = b:getEquipment(Card.SubtypeWeapon)
    check(w and Fk:getCardById(w).name == "luoyang_shovel", "迎驾②: 洛阳铲 is put into your weapon slot at turn start")
    local far = table.find(room.alive_players, function(p) return p ~= b and b:distanceTo(p) > 1 end)
    if far then
      room:useCard{ from = b, tos = { far }, card = Fk:cloneCard("iron_chain") }
      check(b:distanceTo(far) == 1, "迎驾①: after using a card on another character, distance to it counts as 1 this turn")
    end
    if w then
      room:throwCard({ w }, "test", b, b)
      check(room:getCardArea(w) == Card.Void, "迎驾②: 洛阳铲 is destroyed when it leaves your equip area")
    end
  end)
  clear(b) clear(c) c:drawCards(2, "test")
  with({ askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj021__yingjia" then return { c } end
    return {}
  end }, function()
    inTurn(b, function()
      for _, p in ipairs(room:getOtherPlayers(b)) do room:addTableMarkIfNeed(b, "tj021__yingjia-turn", p.id) end
      b:drawCards(1, "test")
      local mine = b:getCardIds("h")[1]
      with({ askToCards = function(self, player, params)
        if params.skill_name == "tj021__yingjia" then return { mine, table.find(player:getCardIds("h"), function(i) return i ~= mine end) } end
        return Room.askToCards(self, player, params)
      end }, function()
        room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("iron_chain") }
      end)
      check(hand(c) == 2 and table.contains(c:getCardIds("h"), mine), "迎驾①: with distance 1 to everyone, take all hand cards of a character and give back as many")
    end)
  end)
  c:setChainState(false)
  -- 探宝 + 摸金
  clear(b) clear(c)
  for _, p in ipairs(room.alive_players) do if p ~= b and p ~= c then clear(p) room:throwCard(p:getCardIds("e"), "test", p, p) end end
  c:drawCards(1, "test")
  -- 摸金任务按 1..15 依次强制选择（测试里改写 askToChoice），检查每个任务都能完成
  local qi, offered = 0, {}
  with({ askToChoice = function(self, player, params)
      if params.skill_name == "tj021__tanbao" then
        table.insert(offered, #params.choices)
        qi = qi + 1
        return "tj021__tanbao_task" .. qi
      end
      return params.choices[1]
    end,
    askToChooseCard = function(self, player, params)
      if type(params.flag) == "table" then return params.flag.card_data[1][2][1] end
      return params.target:getCardIds("he")[1]
    end }, function()
    inTurn(b, function()
      room:throwCard(b:getCardIds("e"), "test", b, b)
      local n_targets = #table.filter(room:getOtherPlayers(b), function(p) return b:inMyAttackRange(p) end)
      act(b, "tj021__tanbao")
      check(b:getMark("@tj021__tanbao_pending") == n_targets and b:getMark("@tj021__tanbao") == "tj021__tanbao_task1", "探宝: takes a card from each character in range and starts a 摸金 for each (%d)", n_targets)
      check(offered[1] == 3, "摸金: choose one of 3 random tasks (offered %s)", tostring(offered[1]))
      check(b:usedSkillTimes("tj021__tanbao", Player.HistoryGame) == 1, "探宝: limited skill is used")
      check(not Fk.skills["tj021__tanbao"]:canUse(b), "探宝: cannot be used again while 摸金 are pending")
      room:setPlayerMark(b, "@tj021__tanbao_pending", 15) -- 把 15 个任务都跑一遍
      local function cur() return b:getMark("@tj021__tanbao") end
      local function done(i, what)
        check(b:getMark("@tj021__tanbao_pending") == 15 - i and (i == 15 and cur() == 0 or cur() == "tj021__tanbao_task" .. (i + 1)),
          "摸金 task %d (%s) completes and the next 摸金 starts (now %s, pending %d)", i, what, tostring(cur()), b:getMark("@tj021__tanbao_pending"))
      end
      local function use(name, to) room:useCard{ from = b, tos = { to or b }, card = Fk:cloneCard(name), extraUse = true } end
      -- 1 三张非基本牌
      local h0 = hand(b)
      use("ex_nihilo") use("ex_nihilo")
      check(cur() == "tj021__tanbao_task1", "摸金 task 1: two non-basic cards are not enough")
      use("ex_nihilo")
      check(hand(b) == h0 + 7, "摸金 reward: one card from the top of the draw pile (hand %d -> %d)", h0, hand(b))
      done(1, "三张非基本牌")
      -- 2 一回合弃置两张牌
      b:drawCards(2, "test")
      room:throwCard({ b:getCardIds("h")[1] }, "test", b, b)
      check(cur() == "tj021__tanbao_task2", "摸金 task 2: one discarded card is not enough")
      room:throwCard({ b:getCardIds("h")[1] }, "test", b, b)
      done(2, "弃置两张牌")
      -- 3 两张装备牌
      for _ = 1, 2 do local e = take(b, function(cd) return cd.type == Card.TypeEquip end) room:useCard{ from = b, tos = { b }, card = Fk:getCardById(e) } end
      done(3, "两张装备牌")
      -- 4 三张基本牌
      for _ = 1, 3 do use("peach") end
      done(4, "三张基本牌")
      -- 5 两张锦囊牌
      use("ex_nihilo") use("ex_nihilo")
      done(5, "两张锦囊牌")
      -- 6 至少2点伤害（可累计）
      dmg(b, c, 1)
      check(cur() == "tj021__tanbao_task6", "摸金 task 6: 1 damage is not enough")
      dmg(b, c, 1)
      done(6, "2点伤害")
      -- 7 令角色进入濒死（直接触发时机，避免真的死人）
      room.logic:trigger(fk.EnterDying, c, { who = c, damage = { from = b, to = c, damage = 1 } })
      done(7, "濒死")
      -- 8 属性伤害
      dmg(b, c, 1, nil, fk.ThunderDamage)
      done(8, "属性伤害")
      -- 9 获得其他角色一张牌
      c:drawCards(1, "test")
      room:obtainCard(b, c:getCardIds("h")[1], false, fk.ReasonPrey, b, "test")
      done(9, "获得角色的牌")
      -- 10 酒杀
      use("slash", c)
      check(cur() == "tj021__tanbao_task10", "摸金 task 10: a slash without 酒 does not count")
      use("analeptic")
      use("slash", c)
      done(10, "酒杀")
      -- 11 连续使用牌指定同一名角色
      use("iron_chain", c)
      check(cur() == "tj021__tanbao_task11", "摸金 task 11: the first card is not enough")
      use("iron_chain", c)
      done(11, "连续指定同一角色")
      -- 12 一回合获得四张牌
      b:drawCards(3, "test")
      check(cur() == "tj021__tanbao_task12", "摸金 task 12: three cards are not enough")
      b:drawCards(1, "test")
      done(12, "获得四张牌")
      -- 13 装备区的牌变为全场最多
      for _, p in ipairs(room.alive_players) do room:throwCard(p:getCardIds("e"), "test", p, p) end
      local e = take(b, function(cd) return cd.type == Card.TypeEquip end)
      room:useCard{ from = b, tos = { b }, card = Fk:getCardById(e) }
      done(13, "装备最多")
      -- 14 延时锦囊牌
      clear(c)
      local l = take(b, function(cd) return cd.trueName == "indulgence" end)
      room:useCard{ from = b, tos = { c }, card = Fk:getCardById(l) }
      done(14, "延时锦囊")
      -- 15 其他角色失去所有手牌
      c:drawCards(2, "test")
      room:throwCard({ c:getCardIds("h")[1] }, "test", c, c)
      check(cur() == "tj021__tanbao_task15", "摸金 task 15: still has a hand card")
      room:throwCard(c:getCardIds("h"), "test", c, c)
      done(15, "失去所有手牌")
      check(b:getMark("@tj021__tanbao_pending") == 0 and b:usedSkillTimes("tj021__tanbao", Player.HistoryGame) == 0, "探宝: reset after all 摸金 are done")
    end)
  end)
  c:setChainState(false) b:setChainState(false)
  for _, p in ipairs(room.alive_players) do room:moveCardTo(p:getCardIds("j"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test") end
end)

T("谋曹植", function()
  give(b, "tj024__luoying|tj024__jiushi|tj024__chengzhang")
  clear(b) clear(c)
  local cl = take(c, function(cd) return cd.suit == Card.Club end)
  local sp = take(c, function(cd) return cd.suit == Card.Spade end)
  yes(function()
    room:throwCard({ cl, sp }, "test", c, c)
    check(hand(b) == 1 and table.contains(b:getCardIds("h"), cl), "落英: gains another's club card discarded")
    local cl2 = take(c, function(cd) return cd.suit == Card.Club and cd.trueName == "slash" end)
    room:useCard{ from = c, tos = { d }, card = Fk:getCardById(cl2), extraUse = true }
    check(not table.contains(b:getCardIds("h"), cl2), "落英: not for cards discarded after use")
  end)
  inTurn(b, function()
    act(b, "tj024__jiushi", {}, {})
    check(not b.faceup and b:getMark("@tj024__jiushi") == 1, "酒诗: turn over to use a virtual analeptic; slash limit +1")
    b:addCardUseHistory("slash", 1)
    check(b:canUse(Fk:cloneCard("slash")), "酒诗: one more slash this turn")
    yes(function() dmg(c, b, 1) end)
    check(b.faceup, "酒诗: after damage taken face down, may turn back")
  end)
  check(b:getMark("@tj024__jiushi") == 0, "酒诗: the bonus ends with your turn")
  room:setPlayerProperty(b, "hp", 18)
  clear(b)
  room:setPlayerMark(b, "@tj024__chengzhang", 0)
  with({ askToChoice = function(self, player, params) return params.choices[1] end }, function()
    local mh = b.maxHp
    for _ = 1, 7 do room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("iron_chain") } end
    check(b.maxHp == mh + 1 and b.hp == 19 and hand(b) == 3, "成章: every 7 cards used -> +1 max hp, recover 1, draw 3 (maxHp %d, hp %d, hand %d)", b.maxHp, b.hp, hand(b))
    local got = b:getTableMark("tj024__chengzhang_got")
    check(#got == 1, "成章: gains one of the four skills not gained before")
  end)
  b:setChainState(false)
end)

T("董允", function()
  give(b, "tj149__bingzheng|tj149__sheyan|tj149__fuguo")
  clear(b) clear(c)
  room:setPlayerProperty(c, "hp", 3)
  c:drawCards(2, "test")
  with({ askToUseActiveSkill = function(self, player, params)
    if params.skill_name == "tj149__bingzheng_active" then return true, { targets = { c }, interaction = "draw1" } end
    return false
  end, askToCards = function(self, player, params)
    if params.skill_name == "tj149__bingzheng" then return { player:getCardIds("h")[1] } end
    return Room.askToCards(self, player, params)
  end }, function()
    inTurn(b, function()
      room.logic:trigger(fk.EventPhaseEnd, b, room.logic:getCurrentEvent():findParent(GameEvent.Phase, true).data)
      check(hand(c) == 4 and hand(b) == 0, "秉正: a character draws 1; hand = hp -> you draw 1 and may give it a card (c %d, b %d)", hand(c), hand(b))
    end)
  end)
  room:setPlayerProperty(c, "hp", 20)
  -- 舍宴
  local pickp
  with({ askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj149__sheyan" then return table.contains(params.targets, pickp) and { pickp } or {} end
    return {}
  end }, function()
    pickp = d
    local hd, hb = d.hp, b.hp
    room:useCard{ from = c, tos = { b }, card = Fk:cloneCard("slash"), extraUse = true }
    check(d.hp == hd - 1 and b.hp == hb - 1, "舍宴: add a target to a basic card that targets you")
    pickp = d
    hd, hb = d.hp, b.hp
    room:useCard{ from = c, tos = { b, d }, card = Fk:cloneCard("slash"), extraUse = true }
    check(d.hp == hd and b.hp == hb - 1, "舍宴: or make the card have no effect on one of the targets")
  end)
  -- 辅国
  clear(b) clear(c)
  b:drawCards(2, "test")
  yes(function()
    inRound(function()
      inTurn(c, function()
        check(hand(b) == 0 and hand(c) == 2, "辅国: gives all your cards to another character at the start of its play phase")
        dmg(c, d, 1)
        check(hand(b) == 1, "辅国: draws 1 after it deals damage this turn while its hand is not smaller than yours")
      end)
      b:drawCards(1, "test")
      local n = hand(b)
      inTurn(d, function()
        check(hand(b) == n, "辅国: once per round")
      end)
    end)
  end)
end)

T("诸葛京", function()
  give(b, "tj353__yanzuo|tj353__zuyin|tj353__pijian")
  room:setPlayerProperty(b, "maxHp", 2)
  room:setPlayerProperty(b, "hp", 2)
  clear(b)
  local s = take(b, function(cd) return cd.name == "slash" end)
  with({ askToUseRealCard = function(self, player, params)
    return { from = player, tos = { c }, card = Fk:getCardById(params.pattern[1]) }
  end }, function()
    inTurn(b, function()
      local hp = c.hp
      act(b, "tj353__yanzuo", { s }, {})
      check(table.contains(b:getPile("tj353__yanzuo"), s), "研作: puts a card on your general card")
      check(c.hp == hp - 1, "研作: then counts as using a basic / normal trick card that is on your general card")
      check(not Fk.skills["tj353__yanzuo"]:canUse(b), "研作: once per play phase")
    end)
  end)
  local duel = take(c, function(cd) return cd.name == "duel" end)
  local hb = b.hp
  room:useCard{ from = c, tos = { b }, card = Fk:getCardById(duel) }
  check(b:getMark("tj353__zuyin") == 1 and table.contains(b:getPile("tj353__yanzuo"), duel), "祖荫: no same-name card -> 研作 limit +1 and the card is put on your general card after it resolves")
  inTurn(b, function()
    b:addSkillUseHistory("tj353__yanzuo", 1)
    check(Fk.skills["tj353__yanzuo"]:canUse(b), "祖荫: 研作 can now be used twice")
  end)
  clear(b)
  local hp = b.hp
  check(slashTo(c, b) == 0 and not table.contains(b:getPile("tj353__yanzuo"), s) and hand(b) == 1, "祖荫: a same-name card -> the card is nullified, the same-name cards are removed and you draw 1")
  -- 辟剑
  local _, ids = take(b, function() return true end, 2)
  b:addToPile("tj353__yanzuo", b:getCardIds("h"), true, "test")
  local n = #b:getPile("tj353__yanzuo")
  with({ askToCards = function(self, player, params)
    if params.skill_name == "tj353__pijian" then return table.slice(player:getPile("tj353__yanzuo"), 1, params.min_num + 1) end
    return Room.askToCards(self, player, params)
  end, askToChoosePlayers = function(self, player, params) return { c } end }, function()
    inTurn(b, function()
      local hc = c.hp
      phaseStart(b, Player.Finish)
      check(#b:getPile("tj353__yanzuo") == n - 2 and c.hp == hc - 2, "辟剑: remove max-hp cards from your general card to deal 2 damage (pile %d -> %d)", n, #b:getPile("tj353__yanzuo"))
    end)
  end)
end)

T("势国渊", function()
  give(b, "tj081__qingdao|tj081__xiugeng|tj081__chenshe")
  clear(b)
  local pick
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj081__qingdao" then return table.contains(params.choices, pick) and pick or "Cancel" end
    return params.choices[1]
  end }, function()
    pick = "tj081__qingdao_jink"
    slashTo(c, b)
    check(hand(b) == 1 and Fk:getCardById(b:getCardIds("h")[1]).name == "jink", "清蹈: damaged by another's damage card -> may get a jink")
    clear(b)
    pick = "tj081__qingdao_slash"
    room:useCard{ from = c, tos = { b }, card = Fk:cloneCard("duel"), }
    local got = b:getCardIds("h")[1]
    check(b.hp < 20 or (got and Fk:getCardById(got).trueName == "slash"), "清蹈: (duel resolved)")
  end)
  -- 修耕
  clear(c) clear(d)
  c:drawCards(2, "test") d:drawCards(2, "test")
  with({ askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj081__xiugeng" then return { c, d } end
    return {}
  end }, function()
    inTurn(b, function() end)
  end)
  check(c:getMark("@tj081__xiugeng_record") == "2", "修耕: records the hand sizes of up to two characters at turn start")
  room:throwCard({ c:getCardIds("h")[1] }, "test", c, c)
  d:drawCards(1, "test")
  local mc = d:getMaxCards()
  inTurn(c, function() check(hand(c) == 3, "修耕: not more than the record at its next draw phase -> draws 2") end, Player.Draw)
  inTurn(d, function() check(d:getMaxCards() == mc + 2, "修耕: not fewer than the record -> hand limit +2") end, Player.Draw)
  room:setPlayerMark(d, MarkEnum.AddMaxCards, 0)
  -- 陈赦
  clear(b) clear(c) clear(d)
  local hs = { take(b, function(cd) return cd.suit == Card.Heart end), take(c, function(cd) return cd.suit == Card.Heart end), take(d, function(cd) return cd.suit == Card.Heart end) }
  room:setPlayerProperty(c, "maxHp", 4)
  room:setPlayerProperty(c, "hp", 1)
  with({ askToSkillInvoke = function() return true end,
    askToCards = function(self, player, params)
      if params.skill_name == "tj081__chenshe" then return { hs[1] } end
      return Room.askToCards(self, player, params)
    end,
    askToChooseCard = function(self, player, params) return params.target:getCardIds("h")[1] end }, function()
    dmg(d, c, 1)
    check(c.hp == 4, "陈赦: recast one card each of you, the dying character and the source; same suit -> it recovers to max hp (hp %d)", c.hp)
    check(hand(b) == 1 and hand(c) == 1 and hand(d) == 1 and not table.contains(b:getCardIds("h"), hs[1]), "陈赦: the cards are recast (each draws 1)")
    check(not b:hasSkill("tj081__chenshe", true), "陈赦: then you lose this skill")
  end)
end)

T("界刘焉", function()
  give(b, "tj322__limu|tj322__tushe|tj322__tongjue")
  room:setPlayerProperty(b, "hp", 18)
  clear(b) clear(c)
  room:moveCardTo(b:getCardIds("j"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
  local dm = take(b, function(cd) return cd.suit == Card.Diamond and cd.type == Card.TypeBasic end)
  local d0 = c:distanceTo(b)
  inTurn(b, function()
    act(b, "tj322__limu", { dm }, {})
    check(b:hasDelayedTrick("indulgence") and b.hp == 19, "立牧: a diamond card as indulgence on yourself, then recover 1")
    check(c:distanceTo(b) == d0 + 1, "立牧②: others' distance to you +X (X = cards in your judge area)")
    local near = table.find(room:getOtherPlayers(b), function(p) return b:inMyAttackRange(p) end)
    b:addCardUseHistory("slash", 2)
    check(near and b:canUseTo(Fk:cloneCard("slash"), near), "立牧①: no times limit against characters in attack range while you have judge cards")
  end)
  yes(function()
    dmg(c, b, 1)
    check(#b:getCardIds("j") == 0 and c:hasDelayedTrick("indulgence"), "立牧③: after another damages you, may swap judge areas (the indulgence keeps its identity)")
  end)
  room:moveCardTo(c:getCardIds("j"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
  -- 图射
  clear(b)
  take(b, function(cd) return cd.type == Card.TypeTrick end)
  yes(function()
    room:useCard{ from = b, tos = { c, d }, card = Fk:cloneCard("iron_chain") }
    check(hand(b) == 3, "图射: show your hand; no basic card -> draw X (X = number of targets)")
    clear(b)
    take(b, function(cd) return cd.type == Card.TypeBasic end)
    room:useCard{ from = b, tos = { c, d }, card = Fk:cloneCard("iron_chain") }
    check(hand(b) == 1, "图射: nothing with a basic card in hand")
  end)
  c:setChainState(false) d:setChainState(false)
  -- 通绝
  room:setPlayerProperty(c, "kingdom", "qun")
  clear(b) clear(c)
  b:drawCards(1, "test")
  local g1 = b:getCardIds("h")[1]
  with({ askToChooseCardsAndPlayers = function(self, player, params)
    return { c }, { g1 }
  end, askToSkillInvoke = function() return true end }, function()
    inTurn(b, function()
      act(b, "tj322__tongjue")
      check(table.contains(c:getCardIds("h"), g1), "通绝: gives hand cards to other qun characters, one each")
      check(dmg(b, c, 1) == 0 and hand(b) == 1, "通绝: this turn you may prevent your damage to them and draw 1")
    end)
    check(dmg(b, c, 1) == 1, "通绝: only this turn")
  end)
end)

T("张媱", function()
  give(b, "tj253__yuanyu|tj253__xiyan")
  clear(b) clear(c)
  local suits = { Card.Spade, Card.Heart, Card.Club, Card.Diamond }
  local mine = take(b, function(cd) return cd.suit == Card.Spade end)
  with({ askToSkillInvoke = function(self, player, params) return true end,
    askToChooseCardsAndPlayers = function(self, player, params)
      if params.skill_name == "tj253__yuanyu" then
        return { c }, { table.find(player:getCardIds("h"), function(i) return Fk:getCardById(i).suit == Card.Spade end) or player:getCardIds("h")[1] }
      end
      return {}, {}
    end,
    askToCards = function(self, player, params)
      if params.skill_name == "tj253__yuanyu" then return { player:getCardIds("h")[1] } end
      return Room.askToCards(self, player, params)
    end }, function()
    inRound(function()
      room.logic:trigger(fk.RoundStart, room.current, {})
      check(hand(b) == 2 and #b:getPile("tj253__yuan") == 1, "怨语: at round start, draw 2 and put a hand card face down as 怨")
      check(table.contains(b:getTableMark("tj253__yuanyu_targets"), c.id) and c:getMark("@@tj253__yuanyu") == 0, "怨语: the chosen character is recorded in secret")
      clear(b)
      take(c, function(cd) return cd.suit == Card.Heart end)
      dmg(c, d, 1)
      check(#b:getPile("tj253__yuan") == 2 and hand(c) == 0, "怨语: after it deals 1 damage, it puts a hand card into 怨")
      take(c, function(cd) return cd.suit == Card.Club end)
      inTurn(c, function()
        check(#b:getPile("tj253__yuan") == 3, "怨语: also at the start of its discard phase")
        take(c, function(cd) return cd.suit == Card.Diamond end)
        local mcc = c:getMaxCards()
        dmg(c, d, 1)
        check(#b:getPile("tj253__yuan") <= 1 and hand(b) >= 4, "夕颜: with all four suits, show and take all 怨 (pile %d, hand %d)", #b:getPile("tj253__yuan"), hand(b))
        check(#b:getPile("tj253__yuan") == 1, "夕颜: then you may use 怨语 once (a new 怨 is placed)")
        check(c:getMaxCards() == math.max(0, mcc - 4) and c:prohibitUse(Fk:cloneCard("slash")), "夕颜: outside your turn, the current character gets hand limit -4 and cannot use basic cards this turn")
      end, Player.Discard)
    end)
  end)
end)

T("谋王异", function()
  give(b, "tj028__zhenlie|tj028__miji")
  clear(b) clear(c) clear(d)
  room:setPlayerProperty(b, "maxHp", 20) room:setPlayerProperty(b, "hp", 20)
  c:drawCards(2, "test")
  -- ① 选获得牌
  local choice = "prey"
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj028__zhenlie" then
      for _, ch in ipairs(params.choices) do
        if ch:find(choice, 1, true) then return ch end
      end
      return "Cancel"
    end
    return params.choices[1]
  end }, function()
    yes(function()
      local hp = b.hp
      room:useCard{ from = c, tos = { b }, card = Fk:cloneCard("slash"), extraUse = true }
      check(b.hp == hp - 1 and hand(b) == 1 and hand(c) == 1,
        "贞烈①: lose 1 hp, the slash has no effect on you, obtain one of the user's cards (hp %d->%d, b %d, c %d)", hp, b.hp, hand(b), hand(c))
      -- ① 选秘计：在别人回合的结束阶段发动
      choice = "miji"
      clear(b)
      inRound(function()
        inTurn(c, function()
          hp = b.hp
          room:useCard{ from = c, tos = { b }, card = Fk:cloneCard("duel") }
          check(b.hp == hp - 1 and b:getMark("@@tj028__zhenlie-turn") == 1, "贞烈①: also works against a normal trick; option 2 is recorded")
          c.phase = Player.Finish
          room.logic:trigger(fk.EventPhaseStart, c, PhaseData:new{ who = c, reason = "game_rule", phase = Player.Finish })
          c.phase = Player.Play
        end)
      end)
    end)
  end)
  check(hand(b) >= b:getLostHp() and b:getLostHp() > 0, "秘计: invoked at the finish phase of another's turn after 贞烈 option 2 (hand %d, lost %d)", hand(b), b:getLostHp())
  -- ② 其他角色对自己使用即时牌：额外结算一次
  yes(function()
    inRound(function()
      inTurn(c, function()
        clear(c)
        local hp, n = b.hp, hand(c)
        room:useCard{ from = c, tos = { c }, card = Fk:cloneCard("ex_nihilo") }
        check(b.hp == hp - 1 and hand(c) == n + 4, "贞烈②: another character's self-targeted instant card resolves twice (c drew %d)", hand(c) - n)
        hp, n = b.hp, hand(c)
        room:useCard{ from = c, tos = { c }, card = Fk:cloneCard("ex_nihilo") }
        check(b.hp == hp and hand(c) == n + 2, "贞烈②: once per turn")
      end)
    end)
  end)
  -- ③ 非卡牌伤害
  clear(b) clear(c)
  b:drawCards(3, "test") c:drawCards(3, "test")
  with({ askToDiscard = function(self, player, params)
    if params.skill_name == "tj028__zhenlie" then
      return table.slice(player:getCardIds("h"), 1, params.max_num + 1)
    end
    return {}
  end, askToChooseCards = function(self, player, params)
    return table.slice(params.target:getCardIds("h"), 1, params.min + 1)
  end }, function()
    local hb, hc = b.hp, c.hp
    dmg(c, b, 2)
    check(hand(b) == 1 and hand(c) == 1 and c.hp == hc - 2 and b.hp == hb - 2,
      "贞烈③: non-card damage -> discard up to that many cards, discard as many of the source's, deal that much damage to it (b %d, c %d, c hp %d->%d)", hand(b), hand(c), hc, c.hp)
    hb, hc = b.hp, c.hp
    dmg(c, b, 1, Fk:cloneCard("slash"))
    check(c.hp == hc and hand(b) == 1, "贞烈③: not for damage dealt by a card")
  end)
  -- 秘计：给出的牌不能被响应
  clear(b) clear(c) clear(d)
  room:setPlayerProperty(b, "maxHp", 4) room:setPlayerProperty(b, "hp", 2)
  local given
  with({ askToChooseCardsAndPlayers = function(self, player, params)
    if params.skill_name == "tj028__miji" then
      given = table.slice(player:getCardIds("h"), 1, params.max_card_num + 1)
      return { c }, given, true
    end
    return {}, {}, false
  end }, function()
    yes(function()
      inRound(function()
        inTurn(b, function()
        end, Player.Finish)
      end)
    end)
  end)
  check(given and #given == 2 and hand(c) == 2 and Fk:getCardById(given[1]):getMark("@@tj028__miji-inhand") > 0,
    "秘计: draw X (lost hp) and give up to X cards to one other character, marked (c hand %d)", hand(c))
  if given then
    local dis
    with({ askToUseCard = function(self, player, params)
      if params.event_data and params.event_data.isDisresponsive then dis = params.event_data:isDisresponsive(player) end
      return nil
    end }, function()
      local cd = Fk:getCardById(given[1])
      local sl = Fk:cloneCard("slash")
      sl:addSubcard(given[1])
      room:useCard{ from = c, tos = { d }, card = sl, extraUse = true }
    end)
    check(dis == true, "秘计: a given card cannot be responded to when used by the receiver (%s)", tostring(dis))
  end
  room:setPlayerProperty(b, "maxHp", 20) room:setPlayerProperty(b, "hp", 20)
  reset()
end)

T("族钟毓", function()
  give(b, "tj073__zhidui|tj073__jiesi|tj073__baozu")
  clear(b) clear(c)
  local zc = "draw2"
  with({ askToChoice = function(self, player, params)
    if params.skill_name == "tj073__zhidui" then return zc end
    if params.skill_name == "tj073__baozu" then return "tj073__zhidui" end
    return params.choices[1]
  end }, function()
    inRound(function()
      inTurn(b, function()
        room:useCard{ from = c, tos = { d }, card = Fk:cloneCard("slash"), extraUse = true }
        local n = hand(b)
        room:useCard{ from = b, tos = { d }, card = Fk:cloneCard("slash") }
        check(hand(b) == n + 2, "智对: same type and name length as the previous used card -> draw 2")
        zc = "tj073__zhidui_times"
        room:useCard{ from = b, tos = { d }, card = Fk:cloneCard("slash") }
        check(b:usedCardTimes("slash", Player.HistoryPhase) == 1, "智对: or the card does not count toward the limit (slash used %d)", b:usedCardTimes("slash", Player.HistoryPhase))
        n = hand(b)
        room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("ex_nihilo") }
        check(not b:hasSkill("tj073__zhidui"), "智对: type and name length both differ -> invalid this turn")
        zc = "draw2"
        n = hand(b)
        room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("ex_nihilo") }
        check(hand(b) == n + 2, "智对: no draw while invalid")
        -- 捷思
        clear(b)
        b:drawCards(3, "test")
        local disc
        with({ askToDiscard = function(self, player, params)
          if params.skill_name == "tj073__jiesi" then
            disc = params.min_num
            local ids = table.slice(player:getCardIds("h"), 1, params.min_num + 1)
            room:throwCard(ids, "tj073__jiesi", player, player)
            return ids
          end
          return {}
        end }, function()
          act(b, "tj073__jiesi", {}, {}, 2)
        end)
        local got = table.filter(b:getCardIds("h"), function(id) return Fk:getCardById(id):getNameLength() == 2 end)
        check(disc == 2 and hand(b) == 2 and b:usedSkillTimes("tj073__jiesi", Player.HistoryPhase) == 0,
          "捷思: obtain a card with a 2-character name from the draw pile, discard 2 cards to reset (hand %d, used %d)", hand(b), b:usedSkillTimes("tj073__jiesi", Player.HistoryPhase))
        with({ askToDiscard = function() return {} end }, function()
          act(b, "tj073__jiesi", {}, {}, 1)
        end)
        check(hand(b) == 3 and Fk:getCardById(b:getCardIds("h")[3]):getNameLength() == 1 and b:usedSkillTimes("tj073__jiesi", Player.HistoryPhase) == 1,
          "捷思: obtains a 1-character card; without the discard the skill stays used")
      end)
    end)
  end)
  -- 保族
  clear(b) clear(c)
  room:setPlayerProperty(b, "hp", 1)
  local target = c
  with({ askToChoices = function(self, player, params)
    return { "indulgence", "supply_shortage" }
  end, askToChoice = function(self, player, params)
    if params.skill_name == "tj073__baozu" then return "tj073__jiesi" end
    return params.choices[1]
  end, askToChoosePlayers = function(self, player, params)
    if params.skill_name == "tj073__baozu" then return { target } end
    return {}
  end, askToSkillInvoke = function() return true end, askToUseCard = function() return nil end }, function()
    inRound(function()
      inTurn(d, function()
        dmg(c, b, 1)
        check(not b.dead and b.hp == 1 and b.chained and c:getMark("@@tj073__baozu") == 1 and
          b:usedSkillTimes("tj073__baozu", Player.HistoryGame) == 1,
          "保族: a dying clan member is chained and recovers 1, then another character is chosen (hp %d, used %d)", b.hp, b:usedSkillTimes("tj073__baozu", Player.HistoryGame))
      end)
      check(b:usedSkillTimes("tj073__baozu", Player.HistoryGame) == 0 and not b:hasSkill("tj073__jiesi", true) and b:hasSkill("tj073__zhidui", true),
        "保族: at the end of a turn, lose another skill to restore it (used %d)", b:usedSkillTimes("tj073__baozu", Player.HistoryGame))
      putTop(function(cd) return cd.suit == Card.Spade end)
      local second = room.draw_pile[1]
      putTop(function(cd) return cd.suit == Card.Spade and cd.id ~= second end)
      inTurn(c, function()
        local turn = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true).data
        local pd = PhaseData:new{ who = c, reason = "game_rule", phase = Player.Judge }
        local pdraw = PhaseData:new{ who = c, reason = "game_rule", phase = Player.Draw }
        local pplay = PhaseData:new{ who = c, reason = "game_rule", phase = Player.Play }
        turn.phase_table = { pd, pdraw, pplay }
        turn.phase_index = 1
        c.phase = Player.Judge
        room.logic:trigger(fk.EventPhaseStart, c, pd)
        c.phase = Player.Play
        check(c:getMark("@@tj073__baozu") == 0 and pplay.skipped == true,
          "保族: at its next judge phase the chosen character judges for two of the three (乐不思蜀 -> skip play)")
        check(pdraw.skipped == true, "保族: 兵粮寸断 -> skip draw")
      end)
    end)
  end)
  room:setPlayerProperty(b, "hp", 20)
  reset()
end)

T("界郭嘉", function()
  give(b, "tj092__dingce|tj092__yiji|tj092__tiandu|tj092__baichu")
  clear(b) clear(c)
  local M = "@tj092__moulve"
  check(Fk.all_card_types["known_both"] ~= nil and Fk.all_card_types["await_exhausted"] ~= nil and
    Fk.all_card_types["chasing_near"] ~= nil and Fk.all_card_types["foresight"] ~= nil, "(test setup) the tricks 百出 needs are loaded")
  room.logic:trigger(fk.RoundStart, nil, RoundData:new{})
  check(b:getMark(M) == 5, "定策: +5 at the start of a round (%d)", b:getMark(M))
  inRound(function()
    inTurn(b, function()
      room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash") }
      room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("ex_nihilo") }
      room:useCard{ from = b, tos = { b }, card = Fk:cloneCard("ex_nihilo") }
    end)
    check(b:getMark(M) == 7, "定策: + the number of card types you used this turn at the end of each turn (%d)", b:getMark(M))
    room:setPlayerMark(b, M, 9)
    room.logic:trigger(fk.RoundStart, nil, RoundData:new{})
    check(b:getMark(M) == 10, "定策: capped at 10")
    -- 百出
    clear(b) clear(c)
    c:drawCards(2, "test")
    inTurn(b, function()
      local n = hand(b)
      act(b, "tj092__baichu", {}, { b }, "foresight")
      check(b:getMark(M) == 7 and hand(b) == n + 2, "百出: 3 points -> 洞烛先机 (mark %d, drew %d)", b:getMark(M), hand(b) - n)
      act(b, "tj092__baichu", {}, { b }, "foresight")
      check(b:getMark(M) == 7, "百出: each trick once per turn")
      local hc = hand(c)
      act(b, "tj092__baichu", {}, { c }, "chasing_near")
      check(b:getMark(M) == 5 and hand(c) == hc - 1, "百出: 2 points -> 逐近弃远 (mark %d, c hand %d->%d)", b:getMark(M), hc, hand(c))
      room:setPlayerMark(b, M, 0)
      local r = act(b, "tj092__baichu", {}, { c }, "known_both")
      check(b:getMark(M) == 0, "百出: unusable without 谋略值")
    end)
  end)
  -- 遗计
  clear(b) clear(c)
  with({ askToSkillInvoke = function() return true end, askToYiji = function() return {} end }, function()
    dmg(c, b, 2)
    check(hand(b) == 6, "遗计: per point of damage draw X+1 (X = lost hp; 2 damage at full hp -> 3+3, got %d)", hand(b))
  end)
  -- 脱离濒死后发动百出
  clear(b)
  room:setPlayerMark(b, M, 5)
  with({ askToUseVirtualCard = function(self, player, params)
    if params.skill_name == "tj092__baichu" and table.contains(params.name, "foresight") then
      local cd = Fk:cloneCard("foresight")
      cd.skillName = "tj092__baichu"
      return { from = player, tos = { player }, card = cd }
    end
  end }, function()
    inRound(function() inTurn(c, function()
      room.logic:trigger(fk.AfterDying, b, { who = b })
    end) end)
  end)
  -- 5 - 3（洞烛先机）+ 1（定策：这个回合用过一种类别的牌）= 3
  check(b:getMark(M) == 3 and hand(b) == 2, "遗计: after surviving dying you may invoke 百出 once (mark %d, hand %d)", b:getMark(M), hand(b))
  -- 天妒
  clear(b) clear(c)
  room:setPlayerMark(b, M, 0)
  local twice = true
  with({ askToUseRealCard = function(self, player, params)
    if params.skill_name == "tj092__tiandu" then
      return { from = player, tos = { player }, card = Fk:getCardById(params.pattern[1]) }
    end
  end, askToSkillInvoke = function() return twice end }, function()
    local id = putTop(function(cd) return cd.name == "ex_nihilo" end)
    room:judge{ who = b, reason = "test", pattern = "." }
    check(hand(b) == 4 and room:getCardArea(id) == Card.DiscardPile, "天妒: use your own judge card, resolving twice (drew %d)", hand(b))
    clear(b)
    id = putTop(function(cd) return cd.name == "ex_nihilo" end)
    room:judge{ who = c, reason = "test", pattern = "." }
    check(hand(b) == 2, "天妒: use another character's judge card, once (drew %d)", hand(b))
  end)
  reset()
end)

T("谋马超", function()
  give(b, "tj105__mashen|tj105__gangqi|tj105__xunchi")
  clear(b) clear(c) clear(d)
  local function horse(p, name)
    local id = take(p, function(cd) return cd.name == name end)
    check(id ~= nil, "(test setup) %s is in the deck", name)
    return id
  end
  local function inTreasure(id)
    return room:getCardArea(id) == Card.PlayerEquip and room:getCardOwner(id) == b and
      b:getEquipment(Card.SubtypeTreasure) == id
  end
  local color = "Cancel"
  local ov = { askToSkillInvoke = function() return true end,
    askToChoice = function(self, player, params)
      if params.skill_name == "tj105__gangqi" then return color end
      return params.choices[1]
    end,
    askToUseCard = function() return nil end, askToResponse = function() return nil end,
    askToDiscard = function() return {} end,
    askToChooseCard = function(self, player, params) return params.target:getCardIds("h")[1] end,
    askToYiji = function() return {} end }
  with(ov, function()
    inRound(function()
      -- 迅驰：坐骑进入装备区摸牌；回合结束获得坐骑
      local dl = horse(c, "dilu")
      room:useCard{ from = c, tos = { c }, card = Fk:getCardById(dl) }
      check(hand(b) == 1, "迅驰: draw 1 when a mount enters an equip area (%d)", hand(b))
      room:throwCard(c:getCardIds("e"), "test", c, c)
      check(hand(b) == 2, "迅驰: draw 1 when a mount leaves an equip area (%d)", hand(b))
      clear(b)
      inTurn(b, function() end)
      local got = b:getCardIds("h")
      check(#got == 1 and (Fk:getCardById(got[1]).sub_type == Card.SubtypeOffensiveRide or Fk:getCardById(got[1]).sub_type == Card.SubtypeDefensiveRide),
        "迅驰: obtain a mount at the end of your turn")
      -- 赤兔
      clear(b)
      local ct = horse(b, "chitu")
      inTurn(b, function()
        room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash") }
        check(inTreasure(ct) and b:getMark("@@tj105__chitu-turn") == 1, "赤兔: after your damage card resolves, 驰骋 puts it into the treasure slot")
        local hp = c.hp
        room:useCard{ from = d, tos = { c }, card = Fk:cloneCard("slash", Card.Heart, 5), extraUse = true }
        check(c.hp == hp - 2, "赤兔: red damage cards deal +1 this turn (%d)", hp - c.hp)
        hp = c.hp
        room:useCard{ from = d, tos = { c }, card = Fk:cloneCard("slash", Card.Spade, 5), extraUse = true }
        check(c.hp == hp - 1, "赤兔: black ones do not")
      end)
      check(b:getMark("@@tj105__chitu-turn") == 0, "赤兔: ends with the turn")
      -- 的卢
      clear(b)
      dl = horse(b, "dilu")
      b:drawCards(1, "test")
      inTurn(c, function()
        local other = table.find(b:getCardIds("h"), function(id) return id ~= dl end)
        room:throwCard({ other }, "test", b, b)
        -- 摸 2 张（两倍于失去数）+ 1 张（的卢进入装备区）+ 1 张（宝物栏里原来的赤兔被替换、离开装备区）
        check(inTreasure(dl) and hand(b) == 4 and b:getMark("@@tj_lure_tiger-turn") == 1,
          "的卢: after losing cards outside your turn (not by use), 驰骋, draw twice as many and become 调离 (hand %d)", hand(b))
        check(room:getCardArea(ct) == Card.DiscardPile, "驰骋: the replaced 赤兔 leaves the treasure slot into the discard pile, not destroyed (area %d)", room:getCardArea(ct))
      end)
      check(b:getMark("@@tj_lure_tiger-turn") == 0, "的卢: 调离 ends with the turn")
      -- 绝影
      clear(b) clear(c)
      local jy = horse(b, "jueying")
      take(c, function(cd) return cd.type == Card.TypeBasic end, 2)
      room:setPlayerProperty(b, "hp", 2)
      inTurn(c, function()
        dmg(c, b, 2)
        local shades = #table.filter(c:getCardIds("h"), function(id) return Fk:getCardById(id).name == "shade" end)
        check(inTreasure(jy) and b.hp == 2 and shades == 2 and hand(c) == 2,
          "绝影: lethal damage from another -> 驰骋, its basic cards become 影, damage reduced by that many (hp %d, shades %d)", b.hp, shades)
      end)
      room:setPlayerProperty(b, "hp", 20)
      -- 爪黄飞电
      clear(b) clear(c)
      local zh = horse(b, "zhuahuangfeidian")
      c:drawCards(4, "test")
      putTop(function(cd) return cd.suit == Card.Heart end)
      inTurn(c, function()
        local hp = d.hp
        room:useCard{ from = c, tos = { d }, card = Fk:cloneCard("slash") }
        check(d.hp == hp - 1 and not inTreasure(zh), "爪黄飞电: not on the first slash")
        room:useCard{ from = c, tos = { d }, card = Fk:cloneCard("slash"), extraUse = true }
        check(inTreasure(zh) and d.hp == hp - 1 and hand(c) == 2,
          "爪黄飞电: the 2nd slash in its own turn is cancelled, the user randomly discards 2 and judges for 闪电 (d %d->%d, c hand %d)", hp, d.hp, hand(c))
      end)
      -- 骅骝
      clear(b) clear(c)
      local hl = horse(b, "hualiu")
      local an = take(c, function(cd) return cd.name == "analeptic" end)
      inTurn(c, function()
        room:useCard{ from = c, tos = { c }, card = Fk:getCardById(an) }
        local hp = d.hp
        room:useCard{ from = c, tos = { d }, card = Fk:cloneCard("slash") }
        check(d.hp == hp - 2 and inTreasure(hl) and table.contains(b:getCardIds("h"), an) and not c.faceup,
          "骅骝: another's 酒杀 dealt damage -> 驰骋, obtain the 酒 from the discard pile, it turns over")
      end)
      if not c.faceup then c:turnOver() end
      -- 紫骍
      clear(b) clear(c)
      local zx = horse(b, "zixing")
      room:setPlayerProperty(c, "hp", 10)
      inTurn(d, function()
        room:recover{ who = c, num = 1, recoverBy = c, skillName = "test" }
        check(inTreasure(zx) and c.hp == 10 and c:getMark("@tj105__zixing") == 1, "紫骍: another's non-peach recovery is prevented (hp %d)", c.hp)
        dmg(d, c, 1)
        check(c.hp == 8 and c:getMark("@tj105__zixing") == 0, "紫骍: after its next damage it loses that much hp (hp %d)", c.hp)
      end)
      -- 大宛
      clear(b) clear(c)
      local dy = horse(b, "dayuan")
      room:setPlayerProperty(b, "hp", 5)
      room:handleAddLoseSkills(c, "tj092__yiji", nil, false)
      inTurn(d, function()
        dmg(d, c, 1)
        check(inTreasure(dy) and b.hp == 2 and not c:hasSkill("tj092__yiji") and c:hasSkill("tj092__yiji", true),
          "大宛: another invokes a non-compulsory skill during damage -> 驰骋, lose half your hp (rounded up), draw as many, that skill is invalid this turn (hp %d)", b.hp)
      end)
      room:handleAddLoseSkills(c, "-tj092__yiji", nil, false)
      room:setPlayerProperty(b, "hp", 20) room:setPlayerProperty(c, "hp", 20)
      -- 其他角色也能驰骋（用户 2026-12-12 裁定）：c 没有迅驰
      clear(b) clear(c) clear(d)
      room:throwCard(b:getCardIds("e"), "test", b, b)
      clear(b)
      local function inTreasureOf(p, id)
        return room:getCardArea(id) == Card.PlayerEquip and room:getCardOwner(id) == p and p:getEquipment(Card.SubtypeTreasure) == id
      end
      local zx2 = horse(c, "zixing")
      room:setPlayerProperty(d, "hp", 10)
      inTurn(b, function()
        local nb, nc = hand(b), hand(c)
        room:recover{ who = d, num = 1, recoverBy = d, skillName = "test" }
        check(inTreasureOf(c, zx2) and d.hp == 10 and d:getMark("@tj105__zixing") == 1,
          "驰骋 by a non-owner: c puts 紫骍 into its own treasure slot and prevents d's recovery (hp %d)", d.hp)
        check(hand(b) == nb + 1 and hand(c) == nc - 1, "迅驰: only the skill owner draws when the mount enters c's equip area (b +%d)", hand(b) - nb)
        dmg(b, d, 1)
        check(d.hp == 8, "紫骍 (non-owner): d loses that much hp after its next damage (hp %d)", d.hp)
      end)
      room:setPlayerProperty(d, "hp", 20)
      clear(c) clear(d)
      local zh2 = horse(c, "zhuahuangfeidian")
      d:drawCards(4, "test")
      putTop(function(cd) return cd.suit == Card.Heart end)
      inTurn(d, function()
        local hp = b.hp
        room:useCard{ from = d, tos = { b }, card = Fk:cloneCard("slash") }
        room:useCard{ from = d, tos = { b }, card = Fk:cloneCard("slash"), extraUse = true }
        check(inTreasureOf(c, zh2) and b.hp == hp - 1 and hand(d) == 2,
          "驰骋 by a non-owner: c's 爪黄飞电 cancels d's 2nd slash, d randomly discards 2 (b %d->%d, d hand %d)", hp, b.hp, hand(d))
      end)
      local ct3 = horse(c, "chitu")
      inTurn(c, function()
        room:useCard{ from = c, tos = { d }, card = Fk:cloneCard("slash") }
        check(inTreasureOf(c, ct3) and c:getMark("@@tj105__chitu-turn") == 1, "驰骋 by a non-owner: 赤兔 after c's own damage card")
      end)
      check(hand(c) == 0, "迅驰: a non-owner gets no mount at the end of its turn (%d)", hand(c))
      -- 场上没有迅驰拥有者时不能驰骋
      room:throwCard(c:getCardIds("e"), "test", c, c)
      clear(c) clear(b)
      room:handleAddLoseSkills(b, "-tj105__xunchi", nil, false)
      local zx3 = horse(c, "zixing")
      room:setPlayerProperty(d, "hp", 10)
      inTurn(b, function()
        room:recover{ who = d, num = 1, recoverBy = d, skillName = "test" }
        check(d.hp == 11 and table.contains(c:getCardIds("h"), zx3), "驰骋: unavailable when no 迅驰 owner is alive")
      end)
      room:setPlayerProperty(d, "hp", 20)
      room:handleAddLoseSkills(b, "tj105__xunchi", nil, false)
      clear(c) clear(d)
      -- 马神
      clear(b) clear(c)
      room:throwCard(b:getCardIds("e"), "test", b, b)
      clear(b)
      local ct2 = horse(c, "chitu")
      room:useCard{ from = c, tos = { c }, card = Fk:getCardById(ct2) }
      clear(b)
      inTurn(b, function()
        local hp = d.hp
        color = "Cancel"
        act(b, "tj105__mashen", {}, { d }, "slash")
        check(d.hp == hp - 1 and room:getCardArea(ct2) == Card.DiscardPile and b:getMark("@tj105__mashen_off-turn") == 1,
          "马神: discard an offensive mount on the field -> counts as using a slash; you count as having that mount this turn")
        check(d:getMark(MarkEnum.UncompulsoryInvalidity .. "-turn") > 0, "钢骑: the slash target's non-compulsory skills are invalid this turn")
        check(act(b, "tj105__mashen", {}, { d }, "slash") == nil or d.hp == hp - 1, "马神: unusable without a mount on the field")
        -- 钢骑
        clear(c) clear(b)
        take(c, function(cd) return cd.color == Card.Red and cd.type == Card.TypeBasic end, 2)
        color = "red"
        hp = c.hp
        local dis
        room.askToUseCard = function(self, player, params)
          if params.event_data and params.event_data.isDisresponsive then dis = params.event_data:isDisresponsive(player) end
          return nil
        end
        room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash") }
        check(c.hp == hp - 2 and dis == true and b:usedCardTimes("slash", Player.HistoryPhase) == 1,
          "钢骑: the shown card matches the declared color -> +1 damage, cannot be responded to, not counted (dealt %d, slash count %d)", hp - c.hp, b:usedCardTimes("slash", Player.HistoryPhase))
        color = "black"
        hp = c.hp
        local n = hand(b)
        room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash"), extraUse = true }
        check(c.hp == hp - 1 and hand(b) == n + 1, "钢骑: a different color -> draw 1")
      end)
    end)
  end)
  reset()
end)

-- games 2026-12-13：断粮的距离修正在客户端也会算（选目标面板），客户端的角色没有 room；
-- 以前用 player.room.logic 查本回合伤害，客户端报错，房间协程崩溃。现在改用回合标记。
T("界徐晃", function()
  give(b, "tj011__duanliang")
  local ss = Fk:cloneCard("supply_shortage")
  local far
  for _, p in ipairs(room:getOtherPlayers(b)) do
    if b:distanceTo(p) > 1 then far = p break end
  end
  -- 模拟客户端：room 字段为 false 的代理对象，代码一旦访问 player.room.xxx 就会报错
  local function bypass()
    local proxy = setmetatable({ room = false }, { __index = b })
    local ok, ret = pcall(function()
      for _, skill in ipairs(room.status_skills[TargetModSkill] or {}) do
        if skill:getSkeleton() and skill:getSkeleton().name == "tj011__duanliang" then
          return skill:bypassDistancesCheck(proxy, ss.skill, ss, far)
        end
      end
    end)
    return ok, ret
  end
  inTurn(b, function()
    local ok, ret = bypass()
    check(ok and ret == true, "断粮: no damage this turn -> 兵粮寸断 ignores distance, also without player.room (client side): %s %s", tostring(ok), tostring(ret))
    dmg(b, c, 1)
    ok, ret = bypass()
    check(ok and not ret, "断粮: after dealing damage this turn the distance limit applies again: %s %s", tostring(ok), tostring(ret))
  end)
  inTurn(b, function()
    local ok, ret = bypass()
    check(ok and ret == true, "断粮: the damage record resets next turn")
  end)
  reset()
end)

-- games2 2026-12-13: 刺北把“刺”里的【借刀杀人】按原牌名使用时只给了一个目标，引擎 addTarget 把空副目标包成 {{}}，
-- collateral.lua:56 拼接 subTargets[1].id 报错。现在需要副目标的牌会另选副目标（无合法副目标则不能按此牌名使用）。
T("韩龙", function()
  give(b, "tj077__cibei")
  local col = take(b, function(cd) return cd.name == "collateral" end)
  local wp = take(c, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
  check(col ~= nil and wp ~= nil, "(test setup) a 借刀杀人 and a weapon are in the deck")
  if not (col and wp) then return end
  room:useCard{ from = c, tos = { c }, card = Fk:getCardById(wp) }
  b:addToPile("tj077__ci", col, true, "test")
  putTop(function(cd) return cd.number >= 2 end)
  local asked_sub
  yes(function()
    room:useCard{ from = b, tos = { c }, card = Fk:cloneCard("slash", Card.Spade, 1), extraUse = true }
  end, {
    askToChoice = function(self, player, params)
      if params.skill_name == "tj077__cibei" then
        if table.contains(params.choices, "tj077__cibei_big") then return "tj077__cibei_big" end
        if table.contains(params.choices, "collateral") then return "collateral" end
      end
      return params.choices[1]
    end,
    askToCards = function(self, player, params)
      if params.skill_name == "tj077__cibei" then return { col } end
      return {}
    end,
    askToChoosePlayers = function(self, player, params)
      if params.skill_name == "tj077__cibei" and params.prompt:find("#tj077__cibei-sub", 1, true) then
        asked_sub = params.targets
      end
      return { params.targets[1] }
    end,
    askToUseCard = function() return nil end,
  })
  check(asked_sub ~= nil and #asked_sub > 0 and not table.contains(asked_sub, c),
    "刺北: using a “刺” 借刀杀人 on the damaged character asks for a sub-target in its attack range")
  check(not table.contains(b:getPile("tj077__ci"), col), "刺北: the 借刀杀人 left the “刺” pile (was used)")
  check(table.contains(b:getCardIds("h"), wp), "刺北: 借刀杀人 resolves (target refuses -> its weapon goes to the user)")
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
  -- T04_ONLY=20,21 只跑第 20、21 个测试（中文名在 Windows 环境变量里会乱码，所以用序号）
  local only = (fk.os or os).getenv("T04_ONLY")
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
H.finish("test_part04")
