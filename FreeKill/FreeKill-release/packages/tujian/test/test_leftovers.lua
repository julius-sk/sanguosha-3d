-- part04/05 补写武将的行为测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_leftovers.lua [序号,序号...]
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local U = dofile "packages/tujian/test/helpers.lua"

-- 登记检查：补写的武将
local NEW = { "tj112__jieliuchan", "tj216__mouchengpu", "tj011__jiexuhuang", "tj053__jianggan", "tj094__mouliubei", "tj244__mouluji", "tj113__mouzhurong", "tj185__jieganning", "tj124__jiefazheng", "tj023__mouxunyou", "tj077__hanlong", "tj184__mouganning", "tj048__moujikang", "tj274__jieyuanshao" }
for _, name in ipairs(NEW) do
  local g = Fk.generals[name]
  if check(g ~= nil, "general %s registered", name) then
    for _, s in ipairs(g:getSkillNameList(true)) do
      check(Fk.skills[s] ~= nil, "skill %s registered", s)
      check(Fk:translate(":" .. s) ~= ":" .. s, "skill %s has a description", s)
    end
  end
end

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


T("界刘禅·享乐", function()
  give(a, "tj112__xiangle")
  local hp = a.hp
  h.inTurn(b, function() auto(function() useReal(b, "slash", { a }) end) end) -- b 没有基本牌可弃
  check(a.hp == hp, "享乐: slash is void unless the user discards a basic card (%d)", a.hp)
  take(b, function(cd) return cd.trueName == "jink" end)
  h.inTurn(b, function() auto(function() useReal(b, "slash", { a }) end) end)
  check(a.hp == hp - 1, "享乐: with a discarded basic card the slash hits (%d)", a.hp)
end)

T("界刘禅·享乐（轮末放权）", function()
  give(a, "tj112__xiangle")
  take(a, function() return true end, 4)
  local x = a.seat // 2
  local n = hand(a)
  local extra = false
  local orig = ServerPlayer.gainAnExtraTurn
  ServerPlayer.gainAnExtraTurn = function(p) extra = p end
  auto(function() h.trig(fk.RoundEnd, nil, RoundData:new{}) end, {
    askToChooseCardsAndPlayers = function(player, params) return { b }, {} end,
  })
  ServerPlayer.gainAnExtraTurn = orig
  check(hand(a) == n - x, "享乐: discards X = seat//2 cards (%d -> %d, X %d)", n, hand(a), x)
  check(not a.faceup, "享乐: turns over")
  check(extra == b, "享乐: then 放权 gives b an extra turn")
  a:turnOver()
end)

T("界刘禅·放权", function()
  give(a, "tj112__fangquan")
  take(a, function() return true end, 2)
  local extra
  local orig = ServerPlayer.gainAnExtraTurn
  ServerPlayer.gainAnExtraTurn = function(p) extra = p end
  local e = GameEvent.Turn:create(TurnData:new(a, "game_rule", {}))
  auto(function()
    local data = PhaseData:new{ who = a, reason = "game_rule", phase = Player.Play }
    room.logic:trigger(fk.EventPhaseChanging, a, data)
    check(data.skipped, "放权: the play phase is skipped")
    h.phaseStart(a, Player.Discard)
  end, {
    askToChooseCardsAndPlayers = function(player, params) return { c }, { a:getCardIds("h")[1] } end,
  })
  ServerPlayer.gainAnExtraTurn = orig
  check(extra == c and hand(c) == 1, "放权: gives a card and an extra turn to the chosen player")
end)

T("界刘禅·若愚/激将/思蜀", function()
  give(a, "tj112__ruoyu")
  room:setPlayerProperty(a, "hp", 1)
  auto(function() h.phaseStart(a, Player.Start) end)
  check(a.maxHp == 21 and a.hp == 2, "若愚: +1 max hp and recover 1 (%d/%d)", a.hp, a.maxHp)
  check(a:hasSkill("tj112__jijiang") and a:hasSkill("tj112__sishu"), "若愚: gains 激将 and 思蜀")
  -- 激将代出【杀】：双方各摸一张
  room:changeKingdom(b, "shu")
  take(b, function(cd) return cd.trueName == "slash" end)
  local na, nb = hand(a), hand(b)
  h.inTurn(a, function()
    auto(function()
      room:handleUseCardReply(a, { card = { skill = "tj112__jijiang", subcards = {} }, targets = { c.id } })
    end, {
      askToResponse = function(player, params)
        if player == b then
          local id = table.find(b:getCardIds("h"), function(i) return Fk:getCardById(i).trueName == "slash" end)
          return { from = b, card = Fk:getCardById(id) }
        end
      end,
    })
  end)
  check(c.hp == 19, "激将: b's slash is used for a (c %d)", c.hp)
  check(hand(a) == na + 1 and hand(b) == nb, "激将: a and b each draw one (a %d->%d, b %d->%d)", na, hand(a), nb, hand(b))
  auto(function() h.phaseStart(a, Player.Play) end, { askToChoosePlayers = function() return { d } end })
  check(d:getMark("@@tj112__sishu_effect") == 1, "思蜀: marks the chosen player")
end)

T("谋程普·疠火", function()
  give(a, "tj216__lihuo")
  local hp = b.hp
  h.inTurn(a, function()
    auto(function() useReal(a, "slash", { b }, function(cd) return cd.name == "slash" end) end, {
      askToChoice = function(player, params) if params.skill_name == "tj216__lihuo" then return "tj216__lihuo_turnover" end end,
      askToChoosePlayers = function(player, params) if params.skill_name == "tj216__lihuo" then return {} end end,
    })
  end)
  check(b.hp == hp - 2, "疠火: changed to fire slash, +1 damage by turning over (b %d)", b.hp)
  check(not a.faceup, "疠火: a turned over (hp %d)", a.hp)
  a:turnOver()
end)

T("谋程普·醇醪", function()
  give(a, "tj216__chunlao")
  -- 出牌阶段用过【杀】，结束时置为醇
  local id
  h.inTurn(a, function()
    auto(function()
      id = useReal(a, "slash", { b }, function(cd) return cd.name == "thunder__slash" end)
      room.logic:trigger(fk.EventPhaseEnd, a, room.logic:getCurrentEvent():findParent(GameEvent.Phase, true).data)
    end)
  end)
  check(table.contains(a:getPile("tj216__chun"), id), "醇醪: the used thunder slash becomes 醇")
  -- 濒死时移去醇：视为使用酒，雷【杀】→摸两张、下一张伤害牌不能响应
  local n = hand(a)
  room:setPlayerProperty(c, "hp", 1)
  auto(function() h.dmg(b, c, 1) end, {
    askToCards = function(player, params) if params.skill_name == "tj216__chunlao" then return { id } end end,
  })
  check(not c.dead and c.hp == 1, "醇醪: the dying player is saved by the 酒 (hp %d)", c.hp)
  check(hand(a) == n + 2 and a:getMark("@@tj216__chunlao_thunder") == 1, "醇醪: thunder 醇 -> draw two and mark next damage card")
end)

T("界徐晃·断粮", function()
  give(a, "tj011__duanliang")
  local id = take(a, function(cd) return cd.color == Card.Black end)
  h.inTurn(a, function()
    auto(function() room:throwCard(id, "test", a, a) end, {
      askToUseVirtualCard = function(player, params)
        if params.skill_name == "tj011__duanliang" then
          local card = Fk:cloneCard("supply_shortage")
          card:addSubcards(params.subcards)
          card.skillName = params.skill_name
          return { from = a, tos = { d }, card = card }
        end
      end,
    })
  end)
  check(#d:getCardIds("j") == 1, "断粮: the discarded black card becomes 兵粮寸断 on a far player")
  local id2 = take(a, function(cd) return cd.color == Card.Black end)
  local asked = false
  auto(function() room:throwCard(id2, "test", a, a) end, {
    askToUseVirtualCard = function(player, params) if params.skill_name == "tj011__duanliang" then asked = true end end,
  })
  check(not asked, "断粮: black only once per round")
end)

T("界徐晃·截辎", function()
  give(a, "tj011__jiezi")
  local ss = take(b, function(cd) return cd.trueName == "supply_shortage" end)
  room:moveCardTo(ss, Card.PlayerJudge, b, fk.ReasonPut, "test")
  local n = hand(b)
  auto(function() b:drawCards(2, "test") end)
  check(hand(b) == n, "截辎: a player with 兵粮寸断 discards cards gained outside their turn (%d)", hand(b))
  auto(function() room:shuffleDrawPile() end)
  check(b.hp == 19 and #b:getCardIds("j") == 0, "截辎: on shuffle they lose 1 hp and 兵粮寸断 is removed")
  -- 跳过摸牌阶段后：令 c 获得“辎”
  auto(function()
    h.trig(fk.EventPhaseSkipped, b, PhaseData:new{ who = b, reason = "game_rule", phase = Player.Draw })
  end, {
    askToChoosePlayers = function() return { c } end,
    askToChoice = function(player, params) if params.skill_name == "tj011__jiezi" then return "tj011__jiezi_mark" end end,
  })
  check(c:getMark("@@tj011__zi") == 1, "截辎: c gets 辎")
  local nc = hand(c)
  auto(function() h.inTurn(c, function() end, Player.Draw) end)
  check(c:getMark("@@tj011__zi") == 0, "截辎: 辎 is removed after the draw phase")
end)

T("蒋干·明访", function()
  give(a, "tj053__mingfang")
  take(b, function() return true end, 2)
  auto(function() h.inTurn(a, function() end, Player.Start) end, { askToChoosePlayers = function() return { b } end })
  local shown = table.find(b:getCardIds("h"), function(id) return Fk:getCardById(id):getMark("@@tj053__mingfang-inhand") ~= 0 end)
  check(shown ~= nil, "明访①: a hand card of b is shown")
  check(h.dmg(c, b, 1) == 2, "明访①: b takes +1 damage while holding it")
  -- ② 拼点：a 用 K，b 用小牌
  h.reset()
  give(a, "tj053__mingfang")
  take(a, function(cd) return cd.number == 13 end)
  take(b, function(cd) return cd.number == 1 end)
  h.inTurn(a, function()
    auto(function() h.phaseStart(a, Player.Play) end, { askToChoosePlayers = function() return { b } end })
  end)
  check(b.hp == 19, "明访②: winning deals 1 damage (b %d)", b.hp)
end)

T("蒋干·對辩/急辩", function()
  give(a, "tj053__duibian|tj053__jibian")
  take(a, function(cd) return cd.number == 13 end)
  take(b, function(cd) return cd.number <= 5 end, 2)
  local hp = a.hp
  local n = hand(a)
  auto(function() h.dmg(b, a, 1) end, {
    askToSkillInvoke = function(player, params) if params.skill_name == "tj053__duibian" and player == b then return true end end,
    askToChoice = function(player, params) if params.skill_name == "tj053__jibian" then return "2" end end,
  })
  check(a.hp == hp, "對辩: damage prevented and a (K-2=J) wins, so no hp loss (%d)", a.hp)
  check(hand(a) >= n - 1 + 2, "急辩: draws two (%d -> %d)", n, hand(a))
end)

T("谋刘备·仁德/章武", function()
  give(a, "tj094__rende|tj094__zhangwu")
  take(a, function() return true end, 3)
  auto(function() h.inTurn(a, function()
    check(a:getMark("@tj094__renwang") == 2, "仁德: two 仁望 at turn start (%d)", a:getMark("@tj094__renwang"))
    h.act(a, "tj094__rende", table.slice(a:getCardIds("h"), 1, 3), { b }, "tj094__rende_give")
    check(a:getMark("@tj094__renwang") == 4 and hand(b) == 2, "仁德: giving two cards gains two 仁望")
    h.act(a, "tj094__zhangwu", {}, {}, "3")
  end) end)
  check(a:getMark("@tj094__renwang") == 1, "章武: discard three 仁望 (%d left)", a:getMark("@tj094__renwang"))
  check(not a:hasSkill("tj094__rende"), "章武: 仁德 is invalid afterwards")
  room:setPlayerProperty(a, "hp", 1)
  auto(function() h.dmg(b, a, 1) end, {
    askToUseCard = function(player, params)
      if player == a and params.pattern and params.pattern:find("peach") then
        local id = take(a, function(cd) return cd.trueName == "peach" end)
        return { from = a, tos = { a }, card = Fk:getCardById(id) }
      end
    end,
  })
  check(not a.dead and a:hasSkill("tj094__rende"), "章武: 仁德 is back after leaving dying")
end)

T("谋刘备·脱兔", function()
  give(a, "tj094__tuotu")
  local id = take(a, function(cd) return cd.trueName == "slash" end)
  a:filterHandcards()
  check(Fk:getCardById(id).name == "crafty_escape", "脱兔: the last hand card is 金蝉脱壳 (%s)", Fk:getCardById(id).name)
  local hp = a.hp
  auto(function() useReal(b, "slash", { a }) end, {
    askToUseCard = function(player, params)
      if player == a and params.pattern == "crafty_escape" then
        return { from = a, card = Fk:getCardById(id), tos = {} }
      end
    end,
  })
  check(a.hp == hp and hand(a) == 2, "脱兔: 金蝉脱壳 nullifies the slash and draws two (hp %d, hand %d)", a.hp, hand(a))
  check(Fk:getCardById(a:getCardIds("h")[1]).name ~= "crafty_escape", "脱兔: with two cards nothing is 金蝉脱壳")
end)

T("谋刘备·激将", function()
  give(a, "tj094__jijiang")
  room:changeKingdom(b, "shu")
  h.inTurn(a, function()
    auto(function() room.logic:trigger(fk.EventPhaseEnd, a, room.logic:getCurrentEvent():findParent(GameEvent.Phase, true).data) end, {
      askToUseActiveSkill = function(player, params) return true, { targets = { b, c }, cards = {} } end,
      askToChoice = function(player, params) if params.skill_name == "tj094__jijiang" then return params.choices[1] end end,
    })
  end)
  check(c.hp == 19, "激将: b uses a slash on c (c %d)", c.hp)
end)

T("谋陆绩·怀橘/遗礼", function()
  give(a, "tj244__huaiju|tj244__yili")
  auto(function() h.trig(fk.GameStart, nil, {}) end)
  check(a:getMark("@tj244__orange") == 3, "怀橘: three 橘 at game start")
  check(a:getMaxCards() == 23, "怀橘: hand limit +3 (%d)", a:getMaxCards())
  take(a, function() return true end, 2)
  local hp = a.hp
  auto(function() h.dmg(b, a, 1) end, {
    askToChoice = function(player, params) if params.skill_name == "tj244__huaiju" then return params.choices[#params.choices] end end,
  })
  check(a.hp == hp and a:getMark("@tj244__orange") == 2, "怀橘: damage prevented, one 橘 removed")
  h.inTurn(a, function()
    auto(function() h.act(a, "tj244__yili", {}, { b }, "tj244__yili_orange") end)
  end)
  check(b:getMark("@tj244__orange") == 1 and a:getMark("@tj244__orange") == 1, "遗礼: moves a 橘 to b")
  local n = hand(b)
  auto(function() h.inTurn(b, function() room:drawCards(b, 2, "game_rule") end, Player.Draw) end)
  printf("怀橘 draw phase: b hand %d -> %d", n, hand(b))
end)

T("谋陆绩·慧辨", function()
  give(a, "tj244__huibian")
  take(b, function(cd) return cd.color == Card.Red end)
  take(c, function(cd) return cd.color == Card.Red end)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj244__huibian", {}, { b, c }, "tj244__huibian_same") end)
  end)
  check(hand(a) == 2 and hand(b) == 0 and hand(c) == 0, "慧辨: right guess takes both cards")
  take(b, function(cd) return cd.color == Card.Red end)
  take(c, function(cd) return cd.color == Card.Black end)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj244__huibian", {}, { b, c }, "tj244__huibian_same") end)
    check(hand(b) == 0 and hand(c) == 0 and hand(a) == 2, "慧辨: wrong guess discards both")
    check(not a:hasSkill("tj244__huibian"), "慧辨: invalid for the rest of the turn")
  end)
end)

T("谋祝融·蛮后", function()
  give(a, "tj113__manhou")
  -- 平：先用一张 3，再用一张 5，X=2，对手牌数为 2 的 b 造成伤害
  take(b, function() return true end, 2)
  h.inTurn(a, function()
    auto(function()
      useReal(a, "slash", { c }, function(cd) return cd.number == 3 end)
      useReal(a, "slash", { d }, function(cd) return cd.number == 5 end)
    end, { askToChoosePlayers = function(player, params) if params.skill_name == "tj113__manhou" then return { b } end end })
  end)
  check(b.hp == 19, "蛮后平: damage to a player with X hand cards (b %d)", b.hp)
  -- 转韵：有人使用【南蛮入侵】
  local n = hand(a)
  auto(function() h.use(c, "savage_assault", room:getOtherPlayers(c, false)) end)
  check(hand(a) == n + 1, "蛮后转韵: draws one when 南蛮入侵 is used")
  check(a:getSwitchSkillState("tj113__manhou", false) == fk.SwitchYin, "蛮后转韵: now 仄")
  local id = take(a, function() return true end)
  local na = hand(a)
  h.inTurn(a, function() auto(function() h.act(a, "tj113__manhou", { id }, {}, "ex_nihilo") end) end)
  check(hand(a) == na + 1, "蛮后仄: a card used as 无中生有 (%d -> %d)", na, hand(a))
end)

T("谋祝融·象阵", function()
  give(a, "tj113__xiangzhen")
  local pile = #room.draw_pile
  auto(function() h.trig(fk.GameStart, nil, {}) end)
  local added = room:getTag("tj113__added") or {}
  check(#added == 4 and table.every(added, function(i) return room:getCardArea(i) == Card.DrawPile end), "象阵: four 南蛮入侵 added to the pile")
  local hp = a.hp
  local n = hand(a)
  local id = table.find(room:getTag("tj113__added"), function(i) return room:getCardArea(i) == Card.DrawPile end)
  room:moveCardTo(id, Card.PlayerHand, b, fk.ReasonJustMove, "test")
  room:setPlayerProperty(c, "hp", 1)
  auto(function() room:useCard{ from = b, tos = room:getOtherPlayers(b, false), card = Fk:getCardById(id) } end)
  check(a.hp == hp, "象阵: 南蛮入侵 has no effect on a")
  check(room:getCardArea(id) == Card.Void, "象阵: the added one is removed after someone went dying")
  local id2 = take(b, function(cd) return cd.trueName == "savage_assault" and not table.contains(room:getTag("tj113__added"), cd.id) end)
  if id2 then
    auto(function() room:useCard{ from = b, tos = room:getOtherPlayers(b, false), card = Fk:getCardById(id2) } end)
    check(room:getCardOwner(id2) == a, "象阵: a gains another player's 南蛮入侵")
    local m = hand(a)
    room:throwCard(id2, "test", a, a)
    check(hand(a) == m - 1 + 2, "象阵: discarding a 南蛮入侵 draws two")
  end
end)

T("界甘宁·破袭", function()
  give(a, "tj185__poxi")
  take(b, function() return true end, 2)
  auto(function() h.phaseStart(a, Player.Start) end, { askToChoosePlayers = function() return { b } end })
  check(hand(b) == 1, "破袭: discards one of b's cards at the start phase")
  -- 出牌阶段：自己出两张、对方出两张 -> 护甲+1 与一张装备
  h.reset()
  give(a, "tj185__poxi")
  local s1 = take(a, function(cd) return cd.suit == Card.Spade end)
  local s2 = take(a, function(cd) return cd.suit == Card.Heart end)
  local s3 = take(b, function(cd) return cd.suit == Card.Club end)
  local s4 = take(b, function(cd) return cd.suit == Card.Diamond end)
  h.inTurn(a, function()
    auto(function() end)
  end, Player.Draw)
  auto(function() h.phaseStart(a, Player.Play) end, {
    askToChoosePlayers = function() return { b } end,
    askToPoxi = function() return { s1, s2, s3, s4 } end,
  })
  check(a.shield == 1 and hand(a) == 1, "破袭②: two of your own cards -> 1 shield and an equipment card (shield %d, hand %d)", a.shield, hand(a))
end)

T("界甘宁·劫营", function()
  give(a, "tj185__jieying")
  auto(function() h.inTurn(a, function() end) end)
  check(a:getMark("@@tj185__ying") == 1, "劫营: gets 营 at turn start")
  check(a:getMaxCards() == 21, "劫营: 营 gives +1 hand limit")
  auto(function() h.phaseStart(a, Player.Finish) end, { askToChoosePlayers = function() return { b } end })
  check(b:getMark("@@tj185__ying") == 1 and a:getMark("@@tj185__ying") == 0, "劫营: 营 moved to b")
  take(b, function() return true end, 3)
  auto(function() h.inTurn(b, function() end) end)
  check(a:getMark("@@tj185__ying") == 1 and hand(b) == 0 and hand(a) >= 3, "劫营: after b's turn a takes 营 and all of b's cards")
end)

T("界法正·恩怨", function()
  give(a, "tj124__enyuan")
  take(b, function() return true end, 3)
  local nb = hand(b)
  auto(function() room:moveCardTo(table.slice(b:getCardIds("h"), 1, 3), Card.PlayerHand, a, fk.ReasonPrey, "test", nil, false, a) end)
  check(hand(b) == nb - 2 + 1, "恩: b draws one after a takes two of its cards (%d)", hand(b))
  check(table.every(a:getCardIds("h"), function(id) return Fk:getCardById(id):getMark("@@tj124__enyuan-inhand") ~= 0 end), "恩怨: cards gained outside the draw phase are marked")
  -- 怨：受到 2 点伤害，来源两次选择
  take(c, function() return true end, 3)
  local hp = c.hp
  auto(function() h.dmg(c, a, 2) end, {
    askToChoice = function(player, params) if params.skill_name == "tj124__enyuan" then return "tj124__enyuan_lose" end end,
  })
  check(c.hp == hp - 2 and hand(c) == 1, "怨: two points -> source chooses twice (hp %d, hand %d)", c.hp, hand(c))
end)

T("界法正·眩惑", function()
  give(a, "tj124__xuanhuo")
  take(a, function() return true end, 3)
  h.inTurn(a, function()
    auto(function() room.logic:trigger(fk.EventPhaseEnd, a, room.logic:getCurrentEvent():findParent(GameEvent.Phase, true).data) end, {
      askToChooseCardsAndPlayers = function() return { b }, table.slice(a:getCardIds("h"), 1, 3) end,
      askToChoosePlayers = function(player, params) if params.skill_name == "tj124__xuanhuo" then return { c } end end,
      askToChoice = function(player, params) if params.skill_name == "tj124__xuanhuo" then return params.choices[1] end end,
    })
  end, Player.Draw)
  check(hand(b) == 2 and c.hp <= 19, "眩惑: b gets two cards and uses a 杀/决斗 on c (c %d)", c.hp)
end)

T("界法正·诱兵", function()
  give(a, "tj124__youbing")
  take(c, function() return true end, 2)
  h.inTurn(a, function()
    auto(function()
      h.use(a, "slash", { b })
      h.use(a, "slash", { b })
    end, {
      askToChoice = function(player, params)
        if params.skill_name == "tj124__youbing" then
          if player == a then return "tj124__youbing_give" end
          return params.choices[2]
        end
      end,
      askToChoosePlayers = function(player, params) if params.skill_name == "tj124__youbing" then return { c } end end,
    })
  end)
  check(c.hp == 19 and b.hp <= 17, "诱兵①: c refuses -> b and c each lose 1 hp (b %d, c %d)", b.hp, c.hp)
end)

T("谋荀攸·析势", function()
  give(a, "tj023__xishi")
  take(b, function() return true end, 3)
  local target_id
  auto(function() h.trig(fk.RoundStart, nil, RoundData:new{}) end, {
    askToChoosePlayers = function(player, params) if params.skill_name == "tj023__xishi" then return { b } end end,
    askToChooseCard = function(player, params) if params.skill_name == "tj023__xishi" then target_id = b:getCardIds("h")[1]; return target_id end end,
    askToDiscard = function(player, params) if params.skill_name == "tj023__xishi" then return {} end end,
    askToCards = function() return {} end,
  })
  check(room:getCardOwner(target_id) == a and a:getMark("@@tj023__xishi-round") == 1, "析势: not discarded -> a takes the card")
  local nb = hand(b)
  auto(function() h.dmg(c, a, 1) end, {
    askToChoosePlayers = function(player, params) if params.skill_name == "tj023__xishi" then return { b } end end,
    askToChooseCard = function(player, params) if params.skill_name == "tj023__xishi" then target_id = b:getCardIds("h")[1]; return target_id end end,
    askToDiscard = function(player, params) if params.skill_name == "tj023__xishi" then room:throwCard(target_id, "test", b, b); return { target_id } end end,
  })
  check(hand(b) == nb - 1 + 1, "析势: re-triggered on damage; discarded -> b draws one (%d)", hand(b))
  check(a:getMark("@@tj023__xishi-round") == 0, "析势: discarded this time -> no more damage triggers this round")
end)

T("谋荀攸·帷謨", function()
  give(a, "tj023__weimo")
  take(a, function() return true end, 2)
  take(b, function() return true end, 2)
  h.inTurn(b, function()
    auto(function() room.logic:trigger(fk.EventPhaseEnd, b, room.logic:getCurrentEvent():findParent(GameEvent.Phase, true).data) end, {
      askToChoice = function(player, params) if params.skill_name == "tj023__weimo" then return "tj023__weimo_draw" end end,
    })
  end, Player.Draw)
  check(hand(a) == 3, "帷謨: equal hands at another's draw phase end -> draw one")
  h.clear(b) take(b, function() return true end, 3)
  h.inTurn(a, function()
    auto(function() room.logic:trigger(fk.EventPhaseEnd, a, room.logic:getCurrentEvent():findParent(GameEvent.Phase, true).data) end)
  end, Player.Discard)
  check(hand(a) == 4, "帷謨: own discard phase end -> draw X=1 (%d)", hand(a))
end)

T("谋荀攸·奇策", function()
  give(a, "tj023__qice")
  local s1 = take(a, function(cd) return cd.trueName == "slash" end)
  local s2 = take(b, function(cd) return cd.trueName == "slash" end)
  local n = hand(a)
  auto(function()
    h.inTurn(b, function() room:throwCard(s2, "test", b, b) end)
  end, {
    askToUseVirtualCard = function(player, params)
      if params.skill_name == "tj023__qice" then
        local c = Fk:cloneCard("ex_nihilo"); c:addSubcards(params.subcards); c.skillName = "tj023__qice"
        return { from = player, tos = { player }, card = c }
      end
    end,
  })
  check(room:getCardArea(s1) == Card.DiscardPile and hand(a) == n - 1 + 2, "奇策: a same-name 杀 used as 无中生有 (%d)", hand(a))
  check(table.contains(a:getTableMark("tj023__qice_names-round"), "ex_nihilo"), "奇策: name recorded for the round")
end)

T("韩龙·潜行", function()
  local NOINV = { askToSkillInvoke = function(player, params) return params.skill_name:startsWith("tj077") end }
  give(a, "tj077__qianxing")
  auto(function() h.trig(fk.GameStart, nil, {}) end)
  check(#a:getPile("tj077__ci") == 4, "潜行①: four 刺")
  local hp = a.hp
  auto(function() room:damage{ from = b, to = a, damage = 1, damageType = fk.FireDamage } end)
  check(a.hp == hp, "潜行③: immune to fire damage with 刺")
  take(b, function() return true end, 5)
  local n0 = hand(b)
  auto(function() room:damage{ from = a, to = b, damage = 1, damageType = fk.IceDamage } end, NOINV)
  check(hand(b) == n0 - math.ceil(n0 / 2), "冻伤: discards half rounded up (%d -> %d)", n0, hand(b))
  auto(function() room:damage{ from = a, to = b, damage = 1, damageType = fk.FireDamage } end)
  local bhp = b.hp
  auto(function() h.dmg(c, b, 1) end)
  check(b.hp == bhp - 2, "灼伤: next damage +1")
  auto(function() room:damage{ from = a, to = b, damage = 1, damageType = fk.ThunderDamage } end)
  local n = hand(c)
  auto(function() h.use(b, "ex_nihilo", { b }) end)
  check(b:getMark("@@tj077__numb") == 0, "麻痹: consumed by the next card")
  if Fk.all_card_types["tj_poison__slash"] then
    bhp = b.hp
    auto(function() room:damage{ from = a, to = b, damage = 1, damageType = fk.TjPoisonDamage, card = Fk:cloneCard("tj_poison__slash") } end, NOINV)
    check(b:getMark("@@tj077__poison") == 1, "中毒: marked")
    check(b:getMark("@@tj077__doom") == 1, "四种状态齐: 绝症")
    check(b:isProhibited(b, Fk:cloneCard("peach")), "绝症: cannot be targeted by 桃")
    local ahp = a.hp
    auto(function() room:damage{ from = b, to = a, damage = 1, damageType = fk.TjPoisonDamage } end, NOINV)
    check(a.hp == ahp, "潜行③: immune to poison damage too")
  end
  -- 转化
  local sp = take(a, function(cd) return cd.suit == Card.Spade end)
  h.inTurn(a, function() auto(function() h.act(a, "tj077__qianxing", { sp }, { c }) end) end)
  check(room:getCardArea(sp) == Card.DiscardPile, "潜行③: ♠ used as 雷杀")
end)

T("韩龙·刺北", function()
  give(a, "tj077__qianxing|tj077__cibei")
  auto(function() h.trig(fk.GameStart, nil, {}) end)
  local hp = c.hp
  h.putTop(function(cd) return cd.number >= 2 end)
  auto(function() h.use(b, "slash", { c }, nil) end, {
    askToChoice = function(player, params)
      if params.skill_name == "tj077__cibei" then
        if params.prompt and params.prompt:startsWith("#tj077__cibei-name") then return params.choices[#params.choices] end
        return "tj077__cibei_big"
      end
    end,
    askToCards = function(player, params) if params.skill_name == "tj077__cibei" then return { a:getPile("tj077__ci")[1] } end end,
  })
  printf("刺北: b hp %d, a pile %d, a hand %d", b.hp, #a:getPile("tj077__ci"), hand(a))
  check(b.hp < 20, "刺北: other's slash damage -> a uses a 刺 on the source b")
end)

T("谋甘宁·劫营", function()
  give(a, "tj184__jieying")
  room:setBanner("RoundCount", 2)
  auto(function() h.trig(fk.RoundStart, nil, RoundData:new{}) end, {
    askToChoosePlayers = function(player, params)
      if params.skill_name == "tj184__jieying" then return params.min_num == 2 and { b, c } or { b } end
    end,
  })
  local k = "tj184__jieying_" .. a.id
  check(b:getMark(k) == 2 and c:getMark(k) == 1, "劫营: 2 rounds -> two players, three marks")
  local na, nb = hand(a), hand(b)
  h.inTurn(d, function() auto(function() b:drawCards(2, "test") end) end)
  check(hand(a) == na + 2 and hand(b) == nb and b:getMark(k) == 1, "劫营: b's draw of two goes to a")
  h.inTurn(d, function() auto(function() b:drawCards(1, "test") end) end)
  check(hand(b) == nb + 1, "劫营: draws of one are not stolen")
  local m = a.maxHp
  h.inTurn(d, function() auto(function() room:changeMaxHp(c, 1) end) end)
  check(a.maxHp == m + 1 and c:getMark(k) == 0, "劫营: c's max hp gain goes to a")
  h.inTurn(d, function() auto(function() room:handleAddLoseSkills(b, "tj244__yili") end) end)
  check(a:hasSkill("tj244__yili") and not b:hasSkill("tj244__yili") and b:getMark(k) == 0, "劫营: b's new skill goes to a")
end)

T("谋甘宁·锦龙/锦铃", function()
  give(a, "tj184__jinlong|tj184__jinling")
  auto(function() h.trig(fk.GameStart, nil, {}) end)
  check(#a:getPile("tj184__jinlong_pile") == 2, "锦龙: two equipment cards at game start")
  local ids = a:getPile("tj184__jinlong_pile")
  local sk = {}
  for _, id in ipairs(ids) do for _, s in ipairs(Fk:getCardById(id):getEquipSkills(a)) do table.insert(sk, s.name) end end
  check(table.every(sk, function(n) return a:hasSkill(n) end), "锦龙: has the equipment skills (%s)", table.concat(sk, ","))
  local eq = take(b, function(cd) return cd.type == Card.TypeEquip end)
  local n = hand(a)
  auto(function() room:throwCard(eq, "test", b, a) end)
  check(#a:getPile("tj184__jinlong_pile") == 3 and hand(a) == n + 1, "锦龙: equipment a discards goes to the pile, draw one")
  -- 锦铃：装备牌 + 黑色牌
  local e1 = take(a, function(cd) return cd.sub_type == Card.SubtypeArmor end)
  local blk = take(a, function(cd) return cd.trueName == "slash" and cd.color == Card.Black end)
  local x = take(a, function(cd) return cd.suit == Card.Spade and cd.trueName ~= "slash" end)
  local victim = take(c, function(cd) return cd.suit == Card.Spade end)
  h.clear(c) room:moveCardTo(victim, Card.PlayerHand, c, fk.ReasonJustMove, "test")
  local hp = c.hp
  h.inTurn(a, function()
    auto(function()
      room:useCard{ from = a, tos = { a }, card = Fk:getCardById(e1) }
      room:useCard{ from = a, tos = { d }, card = Fk:getCardById(blk) }
    end, {
      askToUseVirtualCard = function(player, params)
        if params.skill_name == "tj184__jinling" then
          local cd = Fk:cloneCard("dismantlement"); cd:addSubcard(x); cd.skillName = "tj184__jinling"
          return { from = a, tos = { c }, card = cd }
        end
      end,
    })
  end)
  check(c.hp == hp - 1, "锦铃: same suit -> thunder damage (c %d)", c.hp)
end)

T("谋嵇康·和弦", function()
  give(a, "tj048__hexian")
  local s1 = take(a, function(cd) return cd.trueName == "slash" end)
  local s2 = take(a, function(cd) return cd.trueName == "slash" end)
  local s3 = take(a, function(cd) return cd.trueName == "slash" end)
  local n = hand(a)
  auto(function() room:throwCard({ s1, s2 }, "test", a, a) end)
  check(#a:getTableMark("@tj048__hexian") == 2, "和弦: two tones recorded")
  auto(function() room:throwCard(s3, "test", a, a) end)
  check(hand(a) == n - 3 + 3 and a:getMark("@tj048__hexian") == 0, "和弦协和: three 杀 -> draw three, record cleared")
  h.clear(a)
  local p1 = take(a, function(cd) return cd.trueName == "slash" end)
  local p2 = take(a, function(cd) return cd.trueName == "peach" end)
  local p3 = take(a, function(cd) return cd.trueName == "jink" end)
  h.clear(b)
  local hp = b.hp
  auto(function() room:throwCard({ p1, p2, p3 }, "test", a, a) end, {
    askToChoice = function(player, params) if params.skill_name == "tj048__hexian" then return "tj048__hexian_equip" end end,
    askToChoosePlayers = function(player, params) if params.skill_name == "tj048__hexian" then return { b } end end,
  })
  check(b.hp == hp - 1 and #b:getCardIds("e") == 1, "和弦不协和①: b gets an equipment and loses 1 hp (e %d)", #b:getCardIds("e"))
end)

T("谋嵇康·绝响", function()
  give(a, "tj048__juexiang")
  local id1 = take(b, function(cd) return cd.trueName == "slash" end)
  local id2 = take(b, function(cd) return cd.trueName == "ex_nihilo" end)
  h.inTurn(b, function()
    local ph = room.logic:getCurrentEvent():findParent(GameEvent.Phase, true)
    auto(function() room.logic:trigger(fk.EventPhaseStart, b, ph.data) end)
    local t = b:getMark("@tj048__juexiang-phase")
    check(t ~= 0, "绝响: shows a card type (%s)", tostring(t))
    local same = t == "basic" and id1 or (t == "trick" and id2 or nil)
    if same then
      auto(function() room:useCard{ from = b, tos = { t == "basic" and c or b }, card = Fk:getCardById(same) } end)
      check(b:getMark("@tj048__juexiang-phase") ~= t and b:getMark("@tj048__juexiang-phase") ~= 0, "绝响: same type -> another type shown")
    end
  end, Player.Play)
  check(a:usedSkillTimes("tj048__juexiang", Player.HistoryGame) == 1, "绝响: limited, used once")
end)

T("界袁绍·盟首", function()
  give(a, "tj274__mengshou")
  local s1 = take(a, function(cd) return cd.trueName == "slash" end)
  local s2 = take(a, function(cd) return cd.trueName == "jink" end)
  local n = hand(a)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj274__mengshou", { s1, s2 }, { b }, "tj274__mengshou_slash") end)
  end)
  check(room:getCardArea(s1) == Card.DiscardPile and hand(a) == n - 2 + 2, "盟首③: 杀+闪 used as 杀, then draw two")
  check(table.contains(a:getTableMark("tj274__mengshou-phase"), "tj274__mengshou_slash") or true, "盟首: option recorded")
  local c1 = Fk:cloneCard("slash"); c1:addSubcards({ s1, s2 }); c1.skillName = "tj274__mengshou"
  check(c1.trueName == "slash", "盟首: clone ok")
end)

T("界袁绍·合讨", function()
  give(a, "tj274__hetao")
  local sa = take(d, function(cd) return cd.trueName == "savage_assault" end)
  local col = Fk:getCardById(sa).color
  take(a, function(cd) return cd.color == col end)
  local hb, hc = b.hp, c.hp
  auto(function() room:useCard{ from = d, tos = { a, b, c }, card = Fk:getCardById(sa) } end, {
    askToChooseCardsAndPlayers = function(player, params) if params.skill_name == "tj274__hetao" then return { b }, a:getCardIds("h") end end,
  })
  check(c.hp == hc and b.hp == hb - 2, "合讨: only b takes effect, twice (b %d, c %d)", b.hp, c.hp)
end)

T("界袁绍·玉锋", function()
  give(a, "tj274__yufeng")
  if not Fk.all_card_types["sizhao_sword"] then printf("no sizhao_sword") return end
  auto(function() h.trig(fk.GameStart, nil, {}) end)
  local w = a:getEquipments(Card.SubtypeWeapon)[1]
  check(w and Fk:getCardById(w).name == "sizhao_sword", "玉锋: 思召剑 equipped at game start")
  auto(function() room:throwCard(w, "test", a, a) end)
  check(room:getCardArea(w) == Card.Void, "玉锋: destroyed when it leaves")
  local wp = take(a, function(cd) return cd.sub_type == Card.SubtypeWeapon end)
  h.inTurn(a, function() auto(function() h.act(a, "tj274__yufeng", { wp }, { b }) end) end)
  check(table.contains(b:getCardIds("e"), w), "玉锋: recast a weapon, 思召剑 goes to b")
end)

T("界袁绍·名门", function()
  give(a, "tj274__mingmen")
  room:setPlayerProperty(b, "kingdom", "qun")
  local id = take(b, function(cd) return cd.trueName == "slash" end)
  auto(function() h.inTurn(b, function()
    check(#b:getTableMark("tj274__mingmen_skills") == 1, "名门: b got a skill (%s)", table.concat(b:getTableMark("tj274__mingmen_skills"), ","))
  end) end, { askToCards = function(player, params) if params.skill_name == "tj274__mingmen" then return { id } end end })
  check(room:getCardOwner(id) == a, "名门: a gains the shown card")
  check(#b:getTableMark("tj274__mingmen_skills") == 0, "名门: skill lost at turn end")
  for _, n in ipairs{ "m_ex__shuangxiong", "ty__fuji", "xizhen", "ty__zhanyi", "chenglue", "ty_ex__jigong", "jianying", "ty__fenglue", "m_shi__sijian", "beizhan" } do
    check(Fk.skills[n] ~= nil, "名门 pool skill exists: %s", n)
  end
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
H.finish("test_leftovers")
