-- 4v4 牌堆里几张装备牌的行为测试（实战反馈第 2 轮）：姬神弓、护心镜、方天画戟、木牛流马
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_equips.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local U = dofile "packages/tujian/test/helpers.lua"
local check, printf = H.check, H.printf

local deck = require "packages.tujian.pkg.cards.deck"
local function inDeck(name)
  return table.find(deck, function(spec) return spec[1] == name end) ~= nil
end
check(inDeck("tj__halberd") and not inDeck("halberd"), "4v4 deck uses the tujian 方天画戟")
check(inDeck("tj__breastplate") and not inDeck("breastplate"), "4v4 deck uses the tujian 护心镜")
check(inDeck("role__wooden_ox"), "4v4 deck still has 木牛流马 (standard_ex role__wooden_ox)")
for _, n in ipairs{ "tj__halberd", "tj__breastplate" } do
  check(Fk.all_card_types[n] ~= nil, "card %s registered", n)
  check(Fk:translate(n, "zh_CN") ~= n and Fk:translate(":" .. n, "zh_CN") ~= ":" .. n, "card %s translated", n)
end
check(Fk:translate("tj__halberd", "zh_CN") == "方天画戟" and Fk:translate("tj__breastplate", "zh_CN") == "护心镜",
  "override cards keep the original names")
check(not Fk:translate(":jishen_bow", "zh_CN"):find("防止"), "姬神弓 description no longer prevents the damage")

local room = H.newRoom{ scripted = true, seed = 11 }
local h = U.new(room, H)
local P = room.players
local a, b, c, d = P[1], P[2], P[3], P[4]

local function newCard(name, suit, number)
  return room:printCard(name, suit or Card.Spade, number or 7)
end
local function equip(p, name)
  local card = newCard(name)
  room:moveCardIntoEquip(p, card.id, "test", false, p)
  return card.id
end
local function hand(p, name)
  local card = newCard(name)
  room:obtainCard(p, card.id, false, fk.ReasonJustMove, nil, "test")
  return card.id
end

H.run(room, function()
  ------------------------------------------------------------------
  -- 1. 姬神弓：获得目标装备区里的一张牌，伤害照常造成
  ------------------------------------------------------------------
  h.step("姬神弓", function()
    h.reset()
    room:setCurrent(a)
    equip(a, "jishen_bow")
    local armor = equip(b, "dayuan")
    local slash = hand(a, "slash")
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(slash), extraUse = true }
    end)
    printf("姬神弓: target hp %d, armor in %s", b.hp, tostring(room:getCardArea(armor)))
    check(b.hp == 19, "姬神弓: the damage is still dealt (hp %d)", b.hp)
    check(table.contains(a:getCardIds("h"), armor), "姬神弓: the user obtains the target's equip")
    local asked = table.find(h.asked, function(t) return t[2] == "#jishen_bow_skill" end)
    check(asked ~= nil, "姬神弓: the user is asked")

    -- 不发动：伤害照常，装备不动
    h.reset()
    equip(a, "jishen_bow")
    local horse = equip(b, "dilu")
    slash = hand(a, "slash")
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(slash), extraUse = true }
    end, { askToSkillInvoke = function() return false end })
    check(b.hp == 19 and table.contains(b:getCardIds("e"), horse), "姬神弓 declined: damage dealt, equip stays")

    -- 目标没有装备：不询问
    h.reset()
    equip(a, "jishen_bow")
    slash = hand(a, "slash")
    h.asked = {}
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(slash), extraUse = true }
    end)
    check(not table.find(h.asked, function(t) return t[2] == "#jishen_bow_skill" end), "姬神弓: no ask when the target has no equip")

    -- AI：对敌人发动，对队友不发动
    h.reset()
    equip(a, "jishen_bow")
    local foe = table.find(P, function(p) return p ~= a and p.role ~= a.role and not (a.role == "lord" and p.role == "loyalist") and not (a.role == "loyalist" and p.role == "lord") end)
    if foe then
      local fa = equip(foe, "dayuan")
      slash = hand(a, "slash")
      a.serverplayer:setState(fk.Player_Trust)
      room:useCard{ from = a, tos = { foe }, card = Fk:getCardById(slash), extraUse = true }
      a.serverplayer:setState(fk.Player_Online)
      printf("姬神弓 AI: %s(%s) vs %s(%s), shield in %d", a.role, a.general, foe.role, foe.general, room:getCardArea(fa))
      check(table.contains(a:getCardIds("h"), fa), "姬神弓 AI takes an enemy's equip")
    end
  end)

  ------------------------------------------------------------------
  -- 2. 护心镜
  ------------------------------------------------------------------
  h.step("护心镜", function()
    -- (a) 2 点伤害：询问并防止，护心镜进弃牌堆
    h.reset()
    room:setCurrent(a)
    local bp = equip(b, "tj__breastplate")
    local n = h.auto(function() return h.dmg(a, b, 2) end)
    check(b.hp == 20 and room:getCardArea(bp) == Card.DiscardPile, "护心镜 prevents a 2-point damage and is discarded (hp %d)", b.hp)

    -- (b) 1 点不致命：不询问，照常受伤
    h.reset()
    bp = equip(b, "tj__breastplate")
    h.asked = {}
    h.auto(function() h.dmg(a, b, 1) end)
    check(b.hp == 19 and table.contains(b:getCardIds("e"), bp), "护心镜 ignores a non-fatal 1-point damage")
    check(not table.find(h.asked, function(t) return t[2] == "#tj__breastplate_skill" end), "护心镜: not asked for a non-fatal 1-point damage")

    -- (c) 1 点致命（体力 1）：防止
    h.reset()
    bp = equip(b, "tj__breastplate")
    room:setPlayerProperty(b, "hp", 1)
    h.auto(function() h.dmg(a, b, 1) end)
    check(b.hp == 1 and not b.dead and room:getCardArea(bp) == Card.DiscardPile, "护心镜 prevents a fatal 1-point damage")

    -- (d) 护甲也算进「致命」：体力 1 + 护甲 1，1 点伤害不致命
    h.reset()
    bp = equip(b, "tj__breastplate")
    room:setPlayerProperty(b, "hp", 1)
    room:changeShield(b, 1)
    h.auto(function() h.dmg(a, b, 1) end)
    check(b.hp == 1 and b.shield == 0 and table.contains(b:getCardIds("e"), bp), "护心镜: 1 damage absorbed by shield is not fatal")

    -- (e) 无来源伤害
    h.reset()
    bp = equip(b, "tj__breastplate")
    h.auto(function() room:damage{ to = b, damage = 2, skillName = "test" } end)
    check(b.hp == 20 and room:getCardArea(bp) == Card.DiscardPile, "护心镜 prevents a damage without source")

    -- (f) 属性伤害、【杀】造成的伤害（酒杀 2 点）
    h.reset()
    bp = equip(b, "tj__breastplate")
    local slash = hand(a, "fire__slash")
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(slash), extraUse = true, additionalDamage = 1 }
    end, { askToUseCard = function() return nil end })
    check(b.hp == 20 and room:getCardArea(bp) == Card.DiscardPile, "护心镜 prevents a 2-point fire slash (hp %d)", b.hp)

    -- (g) 多段伤害：第一段用掉护心镜，第二段照常
    h.reset()
    bp = equip(b, "tj__breastplate")
    h.auto(function() h.dmg(a, b, 2) h.dmg(a, b, 2) end)
    check(b.hp == 18 and room:getCardArea(bp) == Card.DiscardPile, "护心镜 only blocks once (hp %d)", b.hp)

    -- (h) 铁索传导的致命伤害也能防
    h.reset()
    bp = equip(c, "tj__breastplate")
    a:setChainState(true) c:setChainState(true)
    room:setPlayerProperty(c, "hp", 1)
    h.auto(function() h.dmg(b, a, 1, nil, fk.FireDamage) end)
    check(a.hp == 19 and c.hp == 1 and not c.dead and room:getCardArea(bp) == Card.DiscardPile,
      "护心镜 prevents a fatal chained damage (a %d, c %d)", a.hp, c.hp)

    -- (i) 无视防具：不触发（规则如此）
    h.reset()
    bp = equip(b, "tj__breastplate")
    equip(a, "qinggang_sword")
    slash = hand(a, "slash")
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(slash), extraUse = true, additionalDamage = 1 }
    end, { askToUseCard = function() return nil end })
    check(b.hp == 18 and table.contains(b:getCardIds("e"), bp), "护心镜 is ignored by 青釭剑 (rule)")

    -- (j) 实战里「有时候不触发」的原因：别人在同一时机给伤害 +1。
    --     a 的回合（结算从 a 起按座次 a→b→c），c 有【绝勋】：横置的其他角色受到的属性伤害 +1（c 体力不是最高时）。
    --     1 点火焰伤害打 b：b 先被问（1 点不致命，不触发），随后 c 加到 2 点。原版护心镜因此不触发，图鉴版在确定伤害时判断。
    for _, name in ipairs{ "breastplate", "tj__breastplate" } do
      h.reset()
      room:setCurrent(a)
      h.give(c, "tj181__juexun")
      room:setPlayerProperty(c, "hp", 10)
      b:setChainState(true)
      bp = equip(b, name)
      h.auto(function() h.dmg(a, b, 1, nil, fk.FireDamage) end, {
        -- 只发动护心镜和绝勋，别的（如铁索传导时其他人的技能）一律不发动
        askToSkillInvoke = function(p, params) return params.skill_name:find("breastplate") ~= nil or params.skill_name == "tj181__juexun" end,
      })
      printf("护心镜 (%s) vs 绝勋 +1: b hp %d, armor area %d", name, b.hp, room:getCardArea(bp))
      if name == "breastplate" then
        check(b.hp == 18, "the original 护心镜 misses the +1 added after it (this was the bug; hp %d)", b.hp)
      else
        check(b.hp == 20 and room:getCardArea(bp) == Card.DiscardPile, "the tujian 护心镜 sees the final 2-point damage (hp %d)", b.hp)
      end
    end

    -- (k) 电脑 / 托管：原版没有 AI，默认不发动；图鉴版会发动
    h.reset()
    bp = equip(b, "tj__breastplate")
    b.serverplayer:setState(fk.Player_Trust)
    h.dmg(a, b, 2)
    b.serverplayer:setState(fk.Player_Online)
    check(b.hp == 20 and room:getCardArea(bp) == Card.DiscardPile, "护心镜 is used by the AI (hp %d)", b.hp)
  end)

  ------------------------------------------------------------------
  -- 3. 方天画戟（图鉴版）
  ------------------------------------------------------------------
  h.step("方天画戟", function()
    h.reset()
    room:setCurrent(a)
    equip(a, "tj__halberd")
    check(a:getAttackRange() == 4, "方天画戟 attack range 4")
    -- ① 最后一张手牌是【杀】：目标上限 3
    local s1 = hand(a, "slash")
    local card = Fk:getCardById(s1)
    check(card.skill:getMaxTargetNum(a, card) == 3, "① last hand slash may take 2 extra targets")
    local s2 = hand(a, "slash")
    check(card.skill:getMaxTargetNum(a, card) == 1, "① not the last hand card: 1 target")
    local hps = { b.hp, c.hp, d.hp }
    room:throwCard({ s2 }, "test", a, a)
    h.auto(function()
      room:useCard{ from = a, tos = { b, c, d }, card = card, extraUse = true }
    end, { askToUseCard = function() return nil end })
    check(b.hp == hps[1] - 1 and c.hp == hps[2] - 1 and d.hp == hps[3] - 1, "① a 3-target last-card slash hits all three")

    -- ② 指定目标后弃一张【杀】，额外指定两个目标
    h.reset()
    room:setCurrent(a)
    equip(a, "tj__halberd")
    local use = hand(a, "slash")
    local cost = hand(a, "thunder__slash")
    local keep = hand(a, "jink")
    local offered
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(use), extraUse = true }
    end, {
      askToUseCard = function() return nil end,
      askToChooseCardsAndPlayers = function(p, params)
        if params.skill_name ~= "#tj__halberd_skill" then return nil end
        offered = params.targets
        return { c, d }, { cost }
      end,
    })
    printf("方天画戟②: hp b %d c %d d %d; offered %s", b.hp, c.hp, d.hp,
      table.concat(table.map(offered or {}, function(p) return tostring(p.seat) end), ","))
    check(offered ~= nil, "② the user is asked after targeting")
    check(b.hp == 19 and c.hp == 19 and d.hp == 19, "② the two extra targets are hit too")
    check(room:getCardArea(cost) == Card.DiscardPile and table.contains(a:getCardIds("h"), keep), "② exactly the chosen 【杀】 is discarded")
    if offered then
      check(not table.contains(offered, a) and not table.contains(offered, b), "② offered targets exclude the user and current targets")
      local expect = table.filter(room.alive_players, function(p)
        return p ~= a and p ~= b and a:inMyAttackRange(p) and not a:isProhibited(p, Fk:getCardById(use))
      end)
      check(#offered == #expect and table.every(expect, function(p) return table.contains(offered, p) end),
        "② offered targets follow the normal 【杀】 rules (%d offered, %d legal)", #offered, #expect)
    end

    -- ② 取消：不弃牌、不加目标；可选目标都在攻击范围内
    h.reset()
    room:setCurrent(a)
    equip(a, "tj__halberd")
    use = hand(a, "slash")
    cost = hand(a, "slash")
    local legal
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(use), extraUse = true }
    end, {
      askToUseCard = function() return nil end,
      askToChooseCardsAndPlayers = function(p, params)
        if params.skill_name ~= "#tj__halberd_skill" then return nil end
        legal = params.targets
        return {}, {}
      end,
    })
    check(legal and table.every(legal, function(p) return a:inMyAttackRange(p) end), "② every offered target is in attack range")
    check(table.contains(a:getCardIds("h"), cost), "② cancelling keeps the 【杀】")

    -- ② 手里没有别的【杀】：不询问
    h.reset()
    room:setCurrent(a)
    equip(a, "tj__halberd")
    use = hand(a, "slash")
    hand(a, "jink") hand(a, "jink")
    h.asked = {}
    h.auto(function()
      room:useCard{ from = a, tos = { b }, card = Fk:getCardById(use), extraUse = true }
    end, { askToUseCard = function() return nil end })
    check(not table.find(h.asked, function(t) return t[2] == "#tj__halberd_skill" end), "② no ask without another 【杀】 in hand")

    -- AI：托管时会弃一张【杀】打更多敌人（只要有敌人可选）
    h.reset()
    room:setCurrent(a)
    equip(a, "tj__halberd")
    use = hand(a, "slash")
    cost = hand(a, "slash")
    local foes = table.filter(room.alive_players, function(p) return p ~= a and p.role ~= a.role and a:inMyAttackRange(p) end)
    local first = table.find(room.alive_players, function(p) return p ~= a end)
    a.serverplayer:setState(fk.Player_Trust)
    local before = {}
    for _, p in ipairs(room.alive_players) do before[p] = p.hp end
    room:useCard{ from = a, tos = { first }, card = Fk:getCardById(use), extraUse = true }
    a.serverplayer:setState(fk.Player_Online)
    local hit = #table.filter(room.alive_players, function(p) return p.hp < before[p] end)
    printf("方天画戟 AI: %d characters hit, slash %s", hit, room:getCardArea(cost) == Card.DiscardPile and "discarded" or "kept")
    check(hit >= 1, "方天画戟 AI resolves without error")
  end)

  ------------------------------------------------------------------
  -- 4. 木牛流马（standard_ex 的 role__wooden_ox，私人牌堆 "$role_carriage"）
  --    "$" 开头的私人牌堆：拥有者可见、其他人不可见（引擎 Player:cardVisible）。
  ------------------------------------------------------------------
  h.step("木牛流马", function()
    h.reset()
    local me = room:getPlayerById(Self.id)       -- 测试里唯一有客户端的玩家
    local other = table.find(P, function(p) return p ~= me end)
    local ox = equip(me, "role__wooden_ox")
    local id = hand(me, "peach")
    h.inTurn(me, function()
      h.auto(function() h.act(me, "role__wooden_ox_skill&", { id }, {}) end,
        { askToChoosePlayers = function() return {} end })
    end)
    check(table.contains(me:getPile("$role_carriage"), id), "木牛: the card is under the ox")
    check(me:cardVisible(id) and not other:cardVisible(id), "木牛: visible to the owner only (server)")
    local cme = ClientInstance:getPlayerById(me.id)
    check(table.contains(cme:getPile("$role_carriage"), id) and Self:cardVisible(id), "木牛: the owner's client sees the card")
    check(Fk:translate("$role_carriage", "zh_CN") == "辎", "木牛: pile name is translated")

    -- 别人放牌后把木牛给我：我（新拥有者）能看到，原主人看不到
    h.reset()
    ox = equip(other, "role__wooden_ox")
    id = hand(other, "slash")
    h.inTurn(other, function()
      h.auto(function() h.act(other, "role__wooden_ox_skill&", { id }, {}) end,
        { askToChoosePlayers = function() return { me } end })
    end)
    check(table.contains(me:getCardIds("e"), ox) and table.contains(me:getPile("$role_carriage"), id), "木牛: ox and pile move to the new owner")
    check(me:cardVisible(id) and not other:cardVisible(id), "木牛: the new owner sees the pile, the old one does not")
    check(Self:cardVisible(id), "木牛: the new owner's client sees the pile")
  end)
end)
H.close(room)
H.finish("tujian equips")
