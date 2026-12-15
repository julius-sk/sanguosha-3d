-- 4v4 牌堆（174 张）与两张新牌的测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_deck.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local deck = require "packages.tujian.pkg.cards.deck"
check(#deck == 174, "deck definition has 174 cards (%d)", #deck)
for _, spec in ipairs(deck) do
  check(Fk.all_card_types[spec[1]] ~= nil, "card %s is installed", spec[1])
end

local room = H.newRoom{ scripted = true, seed = 3 }
local function step(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  check(ok, "%s runs without error: %s", name, tostring(err))
end
H.run(room, function()
  local all = table.simpleClone(room.draw_pile)
  table.insertTable(all, room.discard_pile)
  for _, p in ipairs(room.players) do table.insertTable(all, p:getCardIds("hej")) end
  check(#all == 174, "174 cards are in play (%d)", #all)
  local count, key = {}, function(n, s, num) return n .. "|" .. s .. "|" .. num end
  for _, id in ipairs(all) do
    local c = Fk:getCardById(id, true)
    local k = key(c.name, c.suit, c.number)
    count[k] = (count[k] or 0) + 1
  end
  local bad = 0
  for _, spec in ipairs(deck) do
    local k = key(spec[1], spec[2], spec[3])
    if (count[k] or 0) > 0 then count[k] = count[k] - 1
    -- 大小王进入角色区域时会得到随机花色，这里只按牌名核对
    elseif spec[1] == "xihan_treasure" or spec[1] == "guzheng_thunder" then
    else bad = bad + 1 printf("  missing %s", k) end
  end
  check(bad == 0, "every card of the list is present with its suit and number")
  for _, p in ipairs(room.players) do
    local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
    if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
    room:setPlayerProperty(p, "maxHp", 20) room:setPlayerProperty(p, "hp", 20)
  end
  local a, b, c = room.players[1], room.players[2], room.players[3]
  step("舌战群儒", function()
    for _, p in ipairs(room.players) do room:throwCard(p:getCardIds("h"), "test", p, p) end
    local spade = table.filter(room.draw_pile, function(id) return Fk:getCardById(id).suit == Card.Spade end)
    local heart = table.filter(room.draw_pile, function(id) return Fk:getCardById(id).suit == Card.Heart end)
    room:obtainCard(a, spade[1], false, fk.ReasonJustMove, a, "test")
    room:obtainCard(b, spade[2], false, fk.ReasonJustMove, b, "test")
    room:obtainCard(c, heart[1], false, fk.ReasonJustMove, c, "test")
    -- 没人应答：使用者必须展示（自动选牌）；其他人的展示询问被取消 → 受到伤害
    room:useVirtualCard("tj__debate", nil, a, room:getOtherPlayers(a), "test", true)
    check(c.hp == 19, "舌战群儒: a player without a card of that suit takes 1 damage (hp %d)", c.hp)
    check(a.hp == 20, "舌战群儒: the user is not a target")
    printf("舌战群儒: b (has the suit, no reply) hp %d", b.hp)
  end)
  step("偷梁换柱", function()
    room:throwCard(a:getCardIds("e"), "test", a, a)
    room:throwCard(b:getCardIds("e"), "test", b, b)
    local n = 0
    for _, id in ipairs(table.simpleClone(room.draw_pile)) do
      local cd = Fk:getCardById(id)
      if cd.type == Card.TypeEquip and b:hasEmptyEquipSlot(cd.sub_type) then
        room:moveCardIntoEquip(b, id, "test", false, b)
        n = n + 1
        if n == 3 then break end
      end
    end
    check(#b:getCardIds("e") == 3, "setup: target has 3 equips")
    room:useVirtualCard("tj__replace_fake", nil, a, { b }, "test", true)
    check(#a:getCardIds("e") == 2 and #b:getCardIds("e") == 1, "偷梁换柱: half of the difference, rounded up, moves over (%d / %d)",
      #a:getCardIds("e"), #b:getCardIds("e"))
  end)
  step("落井下石", function()
    for _, p in ipairs(room.players) do room:setPlayerProperty(p, "hp", 20) end
    room:setPlayerProperty(b, "hp", 18)
    room:useVirtualCard("tj__stone", nil, a, table.filter(room:getOtherPlayers(a), function(p) return p:isWounded() end), "test", true)
    check(b.hp == 17 and c.hp == 20, "落井下石: only wounded other players take 1 damage (%d / %d)", b.hp, c.hp)
    check(not a:canUseTo(Fk:cloneCard("tj__stone"), c), "落井下石: an unwounded player is not a legal target")
  end)
end)
H.close(room)
H.finish("tujian deck")
