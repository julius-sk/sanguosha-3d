-- 大小王（西汉秘宝 / 古筝雷鬼）的转化与电脑 AI 测试
--   SGS4V4_TEST_EXTRA=tujian timeout 290 python -u packages/sgs4v4/test/luarun.py packages/tujian/test/test_joker.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local deck = require "packages.tujian.pkg.cards.deck"

local VS = "tj_joker_viewas&"
local skel = Fk.skills[VS]:getSkeleton()

-- 1. 牌名范围：只含牌堆里有的基本牌 / 锦囊牌
local in_deck = {}
for _, spec in ipairs(deck) do in_deck[spec[1]] = true end
local small, big = skel.jokerNames(false), skel.jokerNames(true)
printf("小王牌名: %s", table.concat(small, " "))
printf("大王牌名: %s", table.concat(big, " "))
for _, n in ipairs(big) do
  check(in_deck[n], "joker name %s is in the deck", n)
  check(Fk:cloneCard(n).type ~= Card.TypeEquip, "joker name %s is not an equip", n)
end
for _, n in ipairs(small) do check(Fk:cloneCard(n).type == Card.TypeBasic, "small joker name %s is basic", n) end
for _, n in ipairs{ "certamen", "honey_trap", "crossing_the_river_in_white", "bean_soldiers", "jishen_bow", "xihan_treasure", "guzheng_thunder", "heg__nullification" } do
  check(not table.contains(big, n), "%s is not a joker choice", n)
end
for _, n in ipairs{ "indulgence", "supply_shortage", "lightning", "ex_nihilo", "nullification", "tj__drowning" } do
  check(table.contains(big, n), "big joker can be %s", n)
end
for _, n in ipairs{ "slash", "ice__slash", "fire__slash", "thunder__slash", "jink", "peach", "analeptic" } do
  check(table.contains(small, n), "small joker can be %s", n)
end
check(not table.contains(small, "indulgence"), "small joker cannot be a trick")

-- 测试进程有假客户端 ClientInstance（真服务器没有），电脑思考时把它藏起来（同 test_ai_games.lua）
local orig_reply = SmartAI.makeReply
SmartAI.makeReply = function(self, ...)
  local ci = ClientInstance
  ClientInstance = nil
  local ok, ret = pcall(orig_reply, self, ...)
  ClientInstance = ci
  if not ok then error(ret, 0) end
  return ret
end

local room = H.newRoom{ scripted = true, seed = 11 }
local function step(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  check(ok, "%s runs without error: %s", name, tostring(err))
end
H.run(room, function()
  for _, p in ipairs(room.players) do
    local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
    if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 4) room:setPlayerProperty(p, "hp", 4)
  end
  local a = room.players[1]
  local b = table.find(room.players, function(p) return p ~= a and not a:isFriend(p) end)
  local f = table.find(room.players, function(p) return p ~= a and a:isFriend(p) end)
  local function clear(p)
    room:throwCard(p:getCardIds("hej"), "test", p, p)
  end
  local function giveJoker(p, name)
    local c = room:printCard(name)
    room:obtainCard(p, c.id, false, fk.ReasonJustMove, p, "test")
    return c.id
  end
  local vs = Fk.skills[VS]

  step("大王当延时锦囊", function()
    clear(a) clear(b)
    local id = giveJoker(a, "guzheng_thunder")
    check(a:hasSkill(VS, true), "holder has the conversion skill")
    for _, name in ipairs{ "indulgence", "supply_shortage", "lightning" } do
      vs.interaction.data = name
      check(vs:cardFilter(a, id, {}), "big joker can be selected as %s", name)
      local card = vs:viewAs(a, { id })
      check(card and card.name == name, "view as %s", name)
      if name == "lightning" then
        check(card and a:canUse(card) and not a:isProhibited(a, card), "big joker as lightning is usable")
      else
        check(card and a:canUseTo(card, b), "big joker as %s can target an enemy", name)
      end
    end
    vs.interaction.data = "indulgence"
    local card = vs:viewAs(a, { id })
    room:useCard{ from = a, tos = { b }, card = card }
    check(table.contains(b:getCardIds("j"), id), "the joker sits in the target's judge area as indulgence")
    check(b:hasDelayedTrick("indulgence"), "target has indulgence")
    clear(b)
  end)

  step("小王不能当锦囊", function()
    clear(a)
    local id = giveJoker(a, "xihan_treasure")
    vs.interaction.data = "indulgence"
    check(not vs:cardFilter(a, id, {}), "small joker cannot be used as indulgence")
    vs.interaction.data = "slash"
    check(vs:cardFilter(a, id, {}), "small joker can be used as slash")
    vs.interaction.data = nil
  end)

  -- 电脑（托管）接管 a
  a.serverplayer:setState(fk.Player_Trust)

  step("AI 用王当闪", function()
    clear(a)
    local id = giveJoker(a, "xihan_treasure")
    local hp = a.hp
    room:useVirtualCard("slash", nil, b, a, "test", true)
    check(a.hp == hp, "AI dodged the slash with the joker (hp %d -> %d)", hp, a.hp)
    check(not table.contains(a:getCardIds("h"), id), "the joker was spent")
  end)

  step("AI 濒死用王当桃", function()
    clear(a)
    giveJoker(a, "guzheng_thunder")
    room:setPlayerProperty(a, "hp", 1)
    room:damage{ from = b, to = a, damage = 1, skillName = "test" }
    check(a.hp == 1 and not a.dead, "AI saved itself with the joker (hp %d)", a.hp)
    check(#a:getCardIds("h") == 0, "the joker was spent")
  end)

  step("AI 用王当无懈", function()
    if not f then printf("no friend, skipped") return end
    clear(a) clear(f)
    room:obtainCard(f, room.draw_pile[1], false, fk.ReasonJustMove, f, "test")
    giveJoker(a, "guzheng_thunder")
    local n = #f:getCardIds("h")
    room:useVirtualCard("dismantlement", nil, b, f, "test", true)
    check(#a:getCardIds("h") == 0, "AI used the joker as nullification")
    check(#f:getCardIds("h") == n, "the friend kept the card (%d -> %d)", n, #f:getCardIds("h"))
  end)

  step("AI 打出王当杀（南蛮）", function()
    clear(a)
    giveJoker(a, "xihan_treasure")
    room:setPlayerProperty(a, "hp", 4)
    room:useVirtualCard("savage_assault", nil, b, room:getOtherPlayers(b), "test", true)
    check(a.hp == 4, "AI answered savage assault with the joker (hp %d)", a.hp)
  end)

  local function playOnce(p)
    room:setPlayerProperty(p, "phase", Player.Play)
    room.current = p
    local req = Request:new(p, "PlayCard")
    local result = req:getResult(p)
    room:setPlayerProperty(p, "phase", Player.NotActive)
    return result
  end

  step("AI 出牌阶段：体力低时把王当桃", function()
    clear(a)
    giveJoker(a, "xihan_treasure")
    room:setPlayerProperty(a, "hp", 1)
    local result = playOnce(a)
    check(type(result) == "table" and result.interaction_data == "peach", "AI plays the joker as peach at 1 hp")
    if type(result) == "table" then room:handleUseCardReply(a, result) end
    check(a.hp == 2, "AI recovered (hp %d)", a.hp)
  end)

  step("AI 出牌阶段：体力 2 时不把王当进攻牌", function()
    clear(a)
    giveJoker(a, "guzheng_thunder")
    room:setPlayerProperty(a, "hp", 2)
    local result = playOnce(a)
    check(result == "" or (type(result) == "table" and result.interaction_data == "peach"),
      "AI at 2 hp keeps the joker or heals with it (%s)", type(result) == "table" and result.interaction_data or "keeps")
    room:setPlayerProperty(a, "hp", 4)
  end)

  step("AI 出牌阶段：满血时不乱用王", function()
    clear(a)
    giveJoker(a, "xihan_treasure")
    room:setPlayerProperty(a, "hp", 4)
    local result = playOnce(a)
    check(not (type(result) == "table" and result.interaction_data == "peach"), "AI does not waste the joker as peach at full hp")
  end)

  step("AI 出牌阶段：大王当锦囊打敌人", function()
    clear(a)
    giveJoker(a, "guzheng_thunder")
    giveJoker(a, "xihan_treasure")
    room:setPlayerProperty(a, "hp", 4)
    for _, p in ipairs(room.players) do if p ~= a then room:setPlayerProperty(p, "hp", 1) end end
    local result = playOnce(a)
    check(type(result) == "table" and result.card.skill == VS and result.interaction_data ~= "peach",
      "AI uses a joker offensively when it has two of them")
    if type(result) == "table" then
      for _, pid in ipairs(result.targets or {}) do
        check(not a:isFriend(room:getPlayerById(pid)) or result.interaction_data == "ex_nihilo", "AI targets an enemy (%d)", pid)
      end
      room:handleUseCardReply(a, result)
    end
    for _, p in ipairs(room.players) do room:setPlayerProperty(p, "hp", 4) end
  end)
  a.serverplayer:setState(fk.Player_Online)
end)
H.close(room)
H.finish("tujian jokers")
