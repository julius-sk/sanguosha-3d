-- 图鉴衍生牌与相关技能的冒烟测试（smoke test，只验证能加载、能结算、不报错）
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_cards.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf

for _, n in ipairs{ "tj_poison__slash", "jishen_bow", "bean_soldiers", "self_restraint", "add_fuel", "burning_camp",
  "tj__drowning", "tj__lure_tiger", "tj__alliance_feast", "xihan_treasure", "guzheng_thunder" } do
  check(Fk.all_card_types[n] ~= nil, "card type %s registered", n)
  check(Fk:translate(n, "zh_CN") ~= n, "card %s translated", n)
end
for _, n in ipairs{ "graft_flower", "crossing_the_river_in_white" } do
  check(Fk.all_card_types[n] ~= nil, "card type %s registered", n)
  check(Fk.skills[n .. "_skill"] ~= nil, "card skill %s registered", n)
  check(Fk:translate(n, "zh_CN") ~= n, "card %s translated", n)
end
for _, n in ipairs{ "tj289__kuangfu", "tj039__caiyun", "tj187__gongxin" } do
  check(Fk.skills[n] ~= nil, "skill %s registered", n)
end
local room = H.newRoom{ scripted = true, seed = 7 }
H.run(room, function()
  local a, b = room.players[1], room.players[2]
  -- 随机到的武将技能会干扰结算（防止伤害、额外摸牌等），先全部去掉，只测牌本身
  for _, p in ipairs(room.players) do
    local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
    if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
    room:changeShield(p, -p.shield)
    p.hp = p.maxHp
  end
  local piles = table.connect(room.draw_pile, room.discard_pile)
  for _, p in ipairs(room.players) do table.insertTable(piles, p:getCardIds("hej")) end
  local stray = table.filter(piles, function(id)
    local n = Fk:getCardById(id).name
    return n == "crossing_the_river_in_white" or n == "honey_trap"
  end)
  check(#stray == 0, "token cards outside the deck list are not dealt into the game (%d found)", #stray)
  -- 白衣渡江：无人应答时默认选第一项（摸至全场最多）
  a:drawCards(3, "test")
  local max = 0
  for _, p in ipairs(room.alive_players) do max = math.max(max, p:getHandcardNum()) end
  room:useVirtualCard("crossing_the_river_in_white", nil, a, b, "test", true)
  printf("白衣渡江: target hand %d, max %d", b:getHandcardNum(), max)
  check(b:getHandcardNum() == max, "白衣渡江 draws the target up to the maximum")
  -- 移花接木：目标不出杀则交两张牌
  local ha, hb = a:getHandcardNum(), #b:getCardIds("he")
  room:useVirtualCard("graft_flower", nil, a, b, "test", true)
  printf("移花接木: user %d -> %d, target %d -> %d", ha, a:getHandcardNum(), hb, #b:getCardIds("he"))
  check(a:getHandcardNum() == ha + 2 and #b:getCardIds("he") == hb - 2, "移花接木 moves two cards to the user")

  local c, d = room.players[3], room.players[4]
  local function step(name, fn)
    local ok, err = xpcall(fn, debug.traceback)
    check(ok, "%s runs without error: %s", name, tostring(err))
  end
  step("毒杀", function()
    local hp = b.hp
    room:useVirtualCard("tj_poison__slash", nil, a, b, "test", true)
    printf("毒杀: target hp %d -> %d", hp, b.hp)
    check(b.hp <= hp, "毒杀 resolved")
  end)
  step("撒豆成兵", function()
    room:throwCard(a:getCardIds("h"), "test", a, a)
    room:useVirtualCard("bean_soldiers", nil, a, a, "test", true)
    printf("撒豆成兵: hand %d, maxHp %d, kingdom %s", a:getHandcardNum(), a.maxHp, a.kingdom)
    check(a:getHandcardNum() == math.min(a.maxHp, 5), "撒豆成兵 fills the hand")
  end)
  step("故步自封", function()
    room:handleAddLoseSkills(b, "jianxiong", nil, false, true)
    room:useVirtualCard("self_restraint", nil, a, b, "test", true)
    local sealed = b:getTableMark("self_restraint")
    printf("故步自封: sealed %s", table.concat(sealed, ","))
    check(#sealed == 1 and not b:hasSkill(sealed[1]), "故步自封 invalidates one skill")
    room.logic:trigger(fk.TurnEnd, b, {})
    check(#b:getTableMark("self_restraint") == 0 and b:hasSkill(sealed[1]), "故步自封 ends at the target's turn end")
  end)
  step("火上浇油", function()
    local slash = room:printCard("slash", Card.Spade, 7)
    room:obtainCard(c, slash)
    room:useVirtualCard("add_fuel", nil, a, room.alive_players, "test", true)
    check(slash:getMark("@@add_fuel-inhand") > 0, "火上浇油 marks damage cards in hand")
    local hp = d.hp
    room:useCard{ from = c, tos = { d }, card = slash, extraUse = true }
    printf("火上浇油: slash damage %d", hp - d.hp)
    check(hp - d.hp == 2, "marked slash deals +1 damage")
  end)
  step("绽火燎营", function()
    room:useVirtualCard("burning_camp", nil, a, b, "test", true)
  end)
  step("水淹七军", function()
    local hb, hc, nb, nc = b.hp, c.hp, #b:getCardIds("he"), #c:getCardIds("he")
    room:useVirtualCard("tj__drowning", nil, a, { b, c }, "test", true)
    printf("水淹七军: first hp %d->%d cards %d->%d; second hp %d->%d cards %d->%d", hb, b.hp, nb, #b:getCardIds("he"), hc, c.hp, nc, #c:getCardIds("he"))
    check(b.hp == hb - 1 and c.hp == hc - 1, "水淹七军 deals thunder damage to both")
    check(#b:getCardIds("he") == nb - 1 and #c:getCardIds("he") == nc + 1, "first discards one, second draws one")
  end)
  step("调虎离山", function()
    local n = a:getHandcardNum()
    room:useVirtualCard("tj__lure_tiger", nil, a, { b, c }, "test", true)
    check(b:getMark("@@tj_lure_tiger-turn") > 0 and c:getMark("@@tj_lure_tiger-turn") > 0, "调虎离山 removes both targets")
    check(a:getHandcardNum() == n + 1, "调虎离山 user draws exactly one (%d -> %d)", n, a:getHandcardNum())
    local hp = b.hp
    room:damage{ from = a, to = b, damage = 1 }
    check(b.hp == hp, "removed player takes no damage")
    for _, p in ipairs{ b, c } do
      room:setPlayerMark(p, "@@tj_lure_tiger-turn", 0)
      room:setPlayerMark(p, MarkEnum.PlayerRemoved .. "-turn", 0)
    end
  end)
  step("联军盛宴", function()
    local other = table.find(room.alive_players, function(p) return p.kingdom ~= a.kingdom end)
    if not other then printf("联军盛宴: skipped, everyone shares a kingdom") return end
    local n = other:getHandcardNum()
    room:useVirtualCard("tj__alliance_feast", nil, a, other, "test", true)
    check(other:getHandcardNum() == n + 1, "联军盛宴: the chosen kingdom's player draws one")
  end)
  step("大小王", function()
    local small = room:printCard("xihan_treasure")
    local big = room:printCard("guzheng_thunder")
    check(small.suit == Card.NoSuit and big.suit == Card.NoSuit, "jokers have no suit outside a player's area")
    room:obtainCard(a, small)
    room:obtainCard(a, big)
    local s1, s2 = Fk:getCardById(small.id), Fk:getCardById(big.id)
    printf("大小王: small %s, big %s", s1:getSuitString(), s2:getSuitString())
    check(s1.color == Card.Black and s2.color == Card.Red, "jokers get a black / red suit in hand")
    check(a:hasSkill("tj_joker_viewas&", true), "holder gains the conversion skill")
    room:moveCardTo({ small.id, big.id }, Card.DrawPile, nil, fk.ReasonPut, "test", nil, true)
    check(Fk:getCardById(small.id).suit == Card.NoSuit, "suit is lost again in the draw pile")
    check(not a:hasSkill("tj_joker_viewas&", true), "conversion skill is removed with the last joker")
    local judge = { who = d, reason = "test", pattern = "." }
    room:judge(judge)
    printf("大小王: judge result %s", judge.card and judge.card.name or "nil")
    check(judge.card and judge.card.name ~= "xihan_treasure" and judge.card.name ~= "guzheng_thunder", "a joker judge card is re-judged")
  end)

  step("明置", function()
    room:throwCard(b:getCardIds("h"), "test", b, b)
    b:drawCards(2, "test")
    local id1, id2 = b:getCardIds("h")[1], b:getCardIds("h")[2]
    check(not a:cardVisible(id1), "a hidden hand card is not visible to others")
    room:setCardMark(Fk:getCardById(id1), "@@tj_shown-inhand", 1)
    check(a:cardVisible(id1) and not a:cardVisible(id2), "a face-up hand card is visible to others, the rest stay hidden")
    room:throwCard({ id1 }, "test", b, b)
    check(Fk:getCardById(id1):getMark("@@tj_shown-inhand") == 0, "the face-up state ends when the card leaves the hand")
  end)
  step("置入装备区", function()
    room:throwCard(a:getCardIds("e"), "test", a, a)
    local id = table.find(room.draw_pile, function(i) return Fk:getCardById(i).type ~= Card.TypeEquip end)
    local card = Fk:cloneCard("armor__tj_blank")
    card:addSubcard(id)
    room:moveCardIntoEquip(a, card, "test", true, a)
    check(table.contains(a:getCardIds("e"), id), "a non-equip card sits in the equip area")
    check(not a:hasEmptyEquipSlot(Card.SubtypeArmor), "it occupies the armor slot")
    room:throwCard({ id }, "test", a, b)
    check(room:getCardArea(id) == Card.DiscardPile and a:hasEmptyEquipSlot(Card.SubtypeArmor), "it can be discarded by another player like any equip")
  end)
  -- 铁索传导（用户 2026-12-14 试玩反馈「属性杀没传导」）：火 / 雷 / 毒杀打横置角色，其他横置角色也受伤；
  -- 那局录像里其实是先用铁索把已横置的目标「重置」了（铁索是切换状态），再打它，所以本来就不传导。
  step("铁索传导", function()
    for _, p in ipairs{ a, b, c, d } do
      if p.dead then room:revivePlayer(p, false) end
      room:setPlayerProperty(p, "maxHp", 20) room:setPlayerProperty(p, "hp", 20)
      if p.chained then p:setChainState(false) end
    end
    for _, name in ipairs{ "fire__slash", "thunder__slash", "tj_poison__slash" } do
      room:useVirtualCard("iron_chain", nil, a, { b, c }, "test", true)
      check(b.chained and c.chained, "%s: iron chain chains both targets", name)
      local hb, hc, hd = b.hp, c.hp, d.hp
      room:useVirtualCard(name, nil, a, b, "test", true)
      printf("铁索传导 %s: target %d -> %d, chained %d -> %d, unchained %d -> %d", name, hb, b.hp, hc, c.hp, hd, d.hp)
      check(b.hp == hb - 1 and c.hp == hc - 1 and d.hp == hd, "%s conducts to the other chained character only", name)
      check(not b.chained and not c.chained, "%s: both characters are reset after the conduction", name)
    end
    -- 铁索是切换：对已横置的角色再用一次会把它重置，之后打它不传导
    room:useVirtualCard("iron_chain", nil, a, { b, c }, "test", true)
    room:useVirtualCard("iron_chain", nil, a, { b }, "test", true)
    check(not b.chained and c.chained, "iron chain on a chained character resets it")
    local hc = c.hp
    room:useVirtualCard("fire__slash", nil, a, b, "test", true)
    check(c.hp == hc, "no conduction when the target is not chained")
    c:setChainState(false)
  end)
end)
for _, f in ipairs{ "part01/skills/tj232__chouhai.lua", "part01/skills/tj264__zhengyue.lua", "part01/skills/tj001__shigu.lua",
  "part01/skills/tj008__qingguo.lua", "part01/skills/tj106__qiaojiang.lua" } do
  -- 第 2 个包还没装进新月杀：这里只把文件执行一遍，确认语法正确、能建出技能对象
  local ok, ret = pcall(dofile, "packages/tujian/pkg/" .. f)
  check(ok and ret ~= nil, "%s loads: %s", f, tostring(ret))
end
H.close(room)
H.finish("tujian cards")
