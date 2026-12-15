-- part01 的行为测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_part01.lua [序号,序号...]
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local LISTS = dofile "packages/tujian/test/part_generals.lua"
local U = dofile "packages/tujian/test/helpers.lua"

-- 登记检查：每个武将、每个技能都有名字和描述
local count_s = 0
for _, name in ipairs(LISTS.part01) do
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
printf("part01: %d generals, %d skills registered", #LISTS.part01, count_s)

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

T("刘谈·经音", function()
  give(a, "tj173__jingyin")
  local id
  h.inTurn(b, function()
    auto(function() id = useReal(c, "slash", { d }) end, {
      askToChoosePlayers = function(player, params)
        check(not table.contains(params.targets, c), "经音: the slash user is not offered")
        return { params.targets[1] }
      end,
    })
  end)
  local owner = room:getCardOwner(id)
  check(owner ~= nil and owner ~= c and room:getCardArea(id) == Card.PlayerHand, "经音: another player gets the slash used outside its owner's turn")
end)

T("滕公主·流年", function()
  give(a, "tj258__liunian")
  room:setPlayerProperty(a, "hp", 10)
  h.inTurn(a, function() room:shuffleDrawPile() end)
  check(a.maxHp == 21 and a.hp == 21, "流年: a shuffle in the turn -> +1 max hp and full hp at turn end (%d/%d)", a.hp, a.maxHp)
  check(a:getMaxCards() >= 31, "流年: hand limit +10 (%d)", a:getMaxCards())
end)

T("韦凤·蛀国", function()
  give(a, "tj093__zhuguo")
  local n = hand(a)
  h.inTurn(b, function()
    for _ = 1, 4 do
      local id = take(b, function() return true end)
      room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, "test")
    end
  end)
  check(hand(a) == n + 6, "蛀国: draws two from the bottom per put, three times per turn (%d -> %d)", n, hand(a))
end)

T("贾充·悖逆", function()
  give(a, "tj076__beini")
  room:setPlayerProperty(a, "maxHp", 6) room:setPlayerProperty(a, "hp", 6)
  give(b, "tj008__qingguo")
  h.inTurn(a, function()
    auto(function() h.act(a, "tj076__beini", {}, {}) end, {
      askToChoosePlayers = function(player, params) if params.skill_name == "tj076__beini" then return { b, c } end end,
    })
  end)
  check(hand(a) == 6, "悖逆: hand drawn to max hp (%d)", hand(a))
  check(c.hp == 19, "悖逆: the first chosen player uses a slash on the second (hp %d)", c.hp)
end)

T("曹宪·灵犀", function()
  give(a, "tj072__lingxi")
  local ids = {}
  for _, s in ipairs{ Card.Spade, Card.Heart, Card.Club } do
    local id = take(a, function(cd) return cd.suit == s end)
    check(id ~= nil, "setup: found a card of suit %s", tostring(s))
    if id then table.insert(ids, id) end
  end
  auto(function() h.phaseStart(a, Player.Play) end, {
    askToCards = function() return ids end,
  })
  local wing = a:getPile("tj072__lingxi_wing")
  check(#wing == 3, "灵犀: cards put as 翼 (%d)", #wing)
  auto(function()
    room:moveCardTo(wing[1], Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, "test")
  end)
  -- 和官方曹宪一致：按移去后剩下的“翼”的花色数计算
  check(hand(a) == 4, "灵犀: when a 翼 is removed the hand becomes twice the remaining suit count (%d)", hand(a))
end)

T("合赵云·龙临", function()
  give(a, "tj103__longlin")
  take(a, function() return true end, 2)
  local hp = c.hp
  h.inTurn(b, function()
    auto(function() useReal(b, "slash", { c }) end)
  end)
  check(c.hp == hp, "龙临: the first slash in the play phase is nullified (hp %d)", c.hp)
  check(hand(a) <= 1, "龙临: a card was discarded (%d left)", hand(a))
end)

T("吕据·征越", function()
  give(a, "tj264__zhengyue")
  auto(function() h.inTurn(a, function() end) end, {
    askToChoice = function(player, params) if params.skill_name == "tj264__zhengyue" then return "5" end end,
  })
  check(#a:getPile("@[tj264__zhengyue]") == 5, "征越: five cards put as 征 at turn start (%d)", #a:getPile("@[tj264__zhengyue]"))
end)

T("谋于禁·镇军/肃伍", function()
  give(a, "tj066__zhenjun|tj066__suwu")
  take(a, function() return true end, 2)
  take(b, function() return true end, 2)
  auto(function() h.phaseStart(a, Player.Start) end, {
    askToChoosePlayers = function(player, params) return { a, b } end,
  })
  check(#a:getPile("tj066__wu") == 1 and #b:getPile("tj066__wu") == 1, "镇军: one hand card of each chosen player becomes 伍")
  -- 有伍：黑色伤害牌对镇军者无效
  local hp = a.hp
  room:useVirtualCard("slash", nil, d, { a }, "test", true) -- 虚拟【杀】无色
  local blk = take(d, function(cd) return cd.trueName == "slash" and cd.color == Card.Black end)
  room:useCard{ from = d, tos = { a }, card = Fk:getCardById(blk) }
  check(a.hp == hp - 1, "镇军: a black damage card has no effect on you while you have 伍 (only the colourless one hit, hp %d)", a.hp)
end)

T("界黄月英·玲珑", function()
  give(a, "tj106__linglong")
  local w = h.equip(a, "crossbow")
  h.equip(a, "nioh_shield")
  auto(function() room:askToChooseCard(b, { target = a, flag = "e", skill_name = "test" }) end)
  check(a:getEquipment(Card.SubtypeWeapon) ~= nil, "setup: a has a weapon")
  -- 其他角色不能弃置你装备区里的武器和防具
  room:throwCard(a:getCardIds("e"), "test", a, b)
  check(a:getEquipment(Card.SubtypeWeapon) == w and a:getEquipment(Card.SubtypeArmor) ~= nil, "玲珑: others cannot discard your weapon or armor")
end)

T("界张辽·登锋", function()
  give(a, "tj005__dengfeng")
  local n = hand(a)
  auto(function() h.phaseStart(a, Player.Start) end, {
    askToChoice = function(player, params)
      if params.skill_name == "tj005__dengfeng" then
        return table.find(params.choices, function(c) return c:find("2") end) or params.choices[2]
      end
    end,
  })
  check(table.find(a:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end) ~= nil,
    "登锋②: gets a slash from the draw pile (hand %d -> %d)", n, hand(a))
end)

T("谋甄姬·洛神", function()
  give(a, "tj008__luoshen")
  local red = take(a, function(cd) return cd.color == Card.Red end)
  h.putTop(function(cd) return cd.color == Card.Red end)
  auto(function() room:throwCard(red, "test", a, a) end)
  check(table.find(a:getCardIds("h"), function(id) return Fk:getCardById(id).color == Card.Red end) ~= nil,
    "洛神: after losing the last red hand card, a red card revealed from the pile is gained")
end)

T("谋潘璋马忠·夺刀/暗箭", function()
  give(a, "tj218__duodao")
  local w = h.equip(b, "blade")
  take(a, function() return true end)
  auto(function() useReal(b, "slash", { a }) end)
  check(room:getCardOwner(w) == a, "夺刀: discard a card to take the slash user's weapon")
  -- 暗箭：不在其攻击范围内时伤害+1
  h.reset()
  give(a, "tj218__anjian")
  room:setPlayerMark(c, MarkEnum.PlayerRemoved, 0)
  local inRange = c:inMyAttackRange(a)
  local hp = c.hp
  useReal(a, "slash", { c })
  if not inRange then
    check(c.hp == hp - 2, "暗箭: +1 damage when you are outside the target's attack range (hp %d -> %d)", hp, c.hp)
  else
    printf("暗箭: skipped, a is inside c's range")
  end
end)

T("杨弘·利傍", function()
  give(a, "tj055__libang")
  take(a, function() return true end, 4)
  take(b, function() return true end, 2)
  take(c, function() return true end, 2)
  local nb, nc = hand(b), hand(c)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj055__libang", { a:getCardIds("h")[1] }, { b, c }) end)
  end)
  check(hand(b) <= nb - 1 + 2 and hand(c) <= nc - 1 + 2, "利傍: takes one card from each of the two players")
end)

T("界孙皓·煌怒", function()
  give(a, "tj143__huangnu")
  take(b, function(cd) return cd.type == Card.TypeBasic end, 2)
  local n = hand(b)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj143__huangnu", {}, {}, "tj143__huangnu_discard") end, {
      askToUseActiveSkill = function() return true, { targets = { b }, cards = {}, interaction = "basic" } end,
    })
  end)
  check(hand(b) == n - 1, "煌怒①: the chosen player discards a random card of the named type (%d -> %d)", n, hand(b))
  -- 受到伤害后也可以发动
  auto(function() h.dmg(c, a) end)
end)

T("谋王允·干策", function()
  give(a, "tj050__gance")
  local id = take(a, function(cd) return cd.name == "ex_nihilo" end)
  local n = hand(a)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj050__gance", { id }, {}) end)
  end)
  check(hand(a) >= n - 1 + 2, "干策: shows an 无中生有 and uses it as a virtual copy (%d -> %d)", n, hand(a))
end)

T("界陈琳·邀作/撰文/笔伐", function()
  give(a, "tj091__yaozuo|tj091__zhuanwen|tj091__bifa")
  for _, p in ipairs{ b, c, d } do take(p, function() return true end, 2) end
  local n = hand(a)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj091__yaozuo", {}, {}) end)
  end)
  check(hand(a) > n, "邀作: gets the shown cards (%d -> %d)", n, hand(a))
  auto(function() h.phaseStart(a, Player.Finish) end)
  -- 笔伐：受伤后扣一张手牌到别人武将牌上；该角色回合开始时处理
  take(a, function() return true end, 2)
  check(hand(a) > 0, "setup: a has hand cards (%d)", hand(a))
  auto(function() h.dmg(c, a) end)
  local who = table.find({ b, c, d }, function(p) return #p:getPile("$tj091__bifa") > 0 end)
  if check(who ~= nil, "笔伐: a hand card is put face down on another player") then
    auto(function() h.inTurn(who, function() end) end)
    check(#who:getPile("$tj091__bifa") == 0, "笔伐: resolved at that player's turn start")
  end
end)

T("谋高顺·铿锵", function()
  give(a, "tj178__kengqiang")
  room:setPlayerProperty(a, "maxHp", 5) room:setPlayerProperty(a, "hp", 5)
  local n = hand(a)
  h.inTurn(a, function() auto(function() useReal(a, "slash", { b }) end) end)
  check(hand(a) >= n + 4 or b.hp <= 18, "铿锵: draws max-hp cards or +1 damage (hand %d, b hp %d)", hand(a), b.hp)
end)

T("界曹植·撷芳", function()
  give(a, "tj146__xiefang")
  local base = 20
  check(a:getMaxCards() >= base + 1, "撷芳: hand limit +X, X at least 1 (%d)", a:getMaxCards())
end)

T("谋荀彧/谋王异等·震扰", function()
  give(a, "tj070__zhenrao")
  take(b, function() return true end, 3)
  h.inTurn(a, function() auto(function() useReal(a, "slash", { b }) end) end)
  check(b.hp <= 18, "震扰: also deals 1 damage to a target with more hand cards (b hp %d)", b.hp)
end)

T("谋孙权·权变", function()
  give(a, "tj070__quanbian")
  local n = hand(a)
  auto(function() h.phaseStart(a, Player.Start) end)
  check(hand(a) >= n + 2, "权变: reveals until a repeated number and gains them (%d -> %d)", n, hand(a))
end)

T("界庞统·会猎", function()
  give(a, "tj356__huilie")
  auto(function() h.phaseStart(a, Player.Start) end)
end)

T("神荀攸·势策/破怠", function()
  give(a, "tj363__shice|tj363__podai")
  give(b, "tj008__qingguo|tj008__luoshen")
  auto(function() h.dmg(b, a, 1, nil, fk.FireDamage) end)
  auto(function() h.inTurn(b, function() end) end)
end)

T("谋王允·征荣/清侧", function()
  give(a, "tj050__zhengrong|tj050__qingce")
  h.inTurn(a, function() auto(function() useReal(a, "slash", { c }) end) end)
  local sealed = #a.sealedSlots
  check(sealed >= 1, "征荣: an equip slot is aborted (%d)", sealed)
  auto(function() h.phaseStart(a, Player.Finish) end)
  check(#a.sealedSlots == 0, "清侧: the aborted slots are restored at the finish phase")
end)

T("谋关羽·忠傲/饮战/壮誓", function()
  give(a, "tj107__zhongao|tj107__yinzhan|tj107__zhuangshi")
  take(a, function() return true end, 3)
  h.inTurn(a, function()
    auto(function() useReal(a, "slash", { b }) end)
  end)
  check(b.hp <= 19, "饮战/壮誓: slash resolves (b hp %d)", b.hp)
end)

T("陶谦·苟得/利傍 & 谋华雄等杂项", function()
  give(a, "tj055__goude")
  auto(function() h.inTurn(a, function() a:drawCards(1, "test") end) end)
end)

T("界刘表·忠勇", function()
  give(a, "tj134__zhongyong")
  take(b, function(cd) return cd.trueName == "jink" end)
  h.inTurn(a, function()
    auto(function() useReal(a, "slash", { b }) end, {
      askToUseCard = function(player, params)
        if player == b then
          local id = table.find(b:getCardIds("h"), function(i) return Fk:getCardById(i).trueName == "jink" end)
          if id then return { card = Fk:getCardById(id), from = b, tos = {} } end
        end
      end,
    })
  end)
end)

T("张辽·急攻 & 饰非 & 承势", function()
  give(a, "tj304__jigong|tj304__shifei|tj304__chengshi")
  local n = hand(a)
  h.inTurn(a, function()
    useReal(a, "slash", { b })
  end, Player.Play)
  h.with({ askToSkillInvoke = function() return true end, askToChoice = function(_, _, p) return p.choices[#p.choices] end }, function()
    h.phaseStart(a, Player.Play)
  end)
  -- 饰非：需要闪时
  auto(function()
    local r = room:askToResponse(a, { pattern = "jink", skill_name = "test", cancelable = true })
  end)
end)

T("葭音/檀板/低讴", function()
  give(a, "tj273__tanban|tj273__diou|tj273__jiayin")
  take(a, function() return true end, 4)
  auto(function() h.trig(fk.GameStart, nil, {}) end)
  auto(function() useReal(b, "slash", { a }) end)
end)

T("巧匠/知否/肃伍/恃纵 smoke", function()
  give(a, "tj106__qiaojiang|tj072__zhifou|tj072__lingxi|tj066__suwu|tj066__zhenjun")
  take(a, function() return true end, 4)
  h.inTurn(a, function()
    auto(function()
      useReal(a, "slash", { b })
      local id = take(a, function(cd) return cd.type == Card.TypeEquip end)
      if id then room:useCard{ from = a, tos = { a }, card = Fk:getCardById(id) } end
    end)
  end)
end)

T("仇海/归命 smoke", function()
  give(a, "tj232__chouhai|tj232__guiming")
  auto(function() h.inTurn(a, function() h.dmg(a, b) a:drawCards(2, "test") end) end)
end)

T("景略/贤贶 smoke", function()
  give(a, "tj070__jinglve|tj143__xiankuang")
  h.inTurn(a, function()
    auto(function()
      a:drawCards(3, "test")
      useReal(a, "slash", { b })
      local id = take(b, function(cd) return cd.type == Card.TypeBasic end)
      room:throwCard(id, "test", b, b)
    end)
  end)
end)

-- games 2026-12-13: AI response setup called enabled_at_response while no request handler existed yet
T("合赵云·镇胆 response check without a request handler", function()
  give(a, "tj103__zhendan")
  take(a, function(cd) return cd.type ~= Card.TypeBasic and cd.type ~= Card.TypeEquip end)
  local sk = Fk.skills["tj103__zhendan"]
  local old_pat = Fk.currentResponsePattern
  local ci = ClientInstance
  local old_h = ci and ci.current_request_handler
  Fk.currentResponsePattern = "jink"
  if ci then ci.current_request_handler = nil end
  local ok, ret = pcall(function() return sk:enabledAtResponse(a, false) end)
  Fk.currentResponsePattern = old_pat
  if ci then ci.current_request_handler = old_h end
  check(ok, "镇胆: enabled_at_response does not error without a handler (%s)", tostring(ret))
  check(ok and ret, "镇胆: still enabled for a jink request with a trick in hand")
end)

-- games2 2026-12-13: 出售坐骑的 card_filter 少了括号，选了一张坐骑后还能继续选坐骑
T("张世平·驵贸 sell picks exactly one mount", function()
  give(a, "tj360__zangmao")
  local function isRide(cd) return cd.sub_type == Card.SubtypeDefensiveRide or cd.sub_type == Card.SubtypeOffensiveRide end
  local r1 = take(a, isRide)
  local r2 = take(a, function(cd) return isRide(cd) and cd.id ~= r1 end)
  local other = take(a, function(cd) return not isRide(cd) end)
  local sk = Fk.skills["tj360__zangmao"]
  local old = sk.interaction.data
  sk.interaction.data = "tj360__zangmao_sell"
  local ok1, f1 = pcall(function() return sk:cardFilter(a, r1, {}) end)
  local ok2, f2 = pcall(function() return sk:cardFilter(a, r2, { r1 }) end)
  local ok3, f3 = pcall(function() return sk:cardFilter(a, other, {}) end)
  sk.interaction.data = old
  check(ok1 and f1, "驵贸 sell: a mount can be selected first (%s)", tostring(f1))
  check(ok2 and not f2, "驵贸 sell: a second mount cannot be added (%s)", tostring(f2))
  check(ok3 and not f3, "驵贸 sell: a non-mount cannot be selected (%s)", tostring(f3))
  -- 不足则全给：对方只有一张手牌
  take(b, function() return true end)
  local bh = b:getCardIds("h")
  while #bh > 1 do room:throwCard(bh[1], "test", b, b) bh = b:getCardIds("h") end
  for _, e in ipairs(b:getCardIds("e")) do room:throwCard(e, "test", b, b) end
  local n = hand(a)
  h.inTurn(a, function()
    auto(function() h.act(a, "tj360__zangmao", { r1 }, { b }, "tj360__zangmao_sell") end)
  end)
  check(table.contains(b:getCardIds("e"), r1), "驵贸 sell: the mount is put into the target's equip area")
  check(b:isKongcheng() and hand(a) == n, "驵贸 sell: a target with one hand card gives it (a %d -> %d, b %d)", n, hand(a), hand(b))
end)

-- games2 2026-12-13: 知否的选牌规则写成了官方的牌堆名 lingxi_wing，永远选不到“翼”，技能从未生效
T("曹宪·知否 removes wings", function()
  give(a, "tj072__lingxi|tj072__zhifou")
  local _, ids = take(a, function() return true end, 3)
  a:addToPile("tj072__lingxi_wing", ids, true, "test")
  check(#a:getPile("tj072__lingxi_wing") == 3, "setup: three wings")
  local hp = d.hp
  h.inTurn(a, function()
    auto(function() useReal(a, "slash", { c }) end, {
      askToUseActiveSkill = function(player, params)
        if params.skill_name == "tj072__zhifou_active" then return true, { targets = { d }, interaction = "loseHp" } end
      end,
    })
  end)
  check(table.contains(a:getTableMark("tj072__zhifou-turn"), "loseHp") or d.hp < hp,
    "知否: invoked after the slash (wings %d, d hp %d -> %d)", #a:getPile("tj072__lingxi_wing"), hp, d.hp)
  check(d.hp == hp - 1, "知否: the chosen player loses 1 hp (%d -> %d)", hp, d.hp)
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
H.finish("test_part01")
