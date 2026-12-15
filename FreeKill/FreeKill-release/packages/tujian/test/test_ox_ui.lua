-- 木牛流马“辎”常驻手牌区显示（LunarLtk 界面改动）的引擎侧数据测试。
-- 界面（DashboardModel.refreshPileCards）每次移牌后按 Self:getPile("$role_carriage") 且 Self:cardVisible(id) 取牌；
-- 这里检查各种情况下这两个数据是否正确。
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_ox_ui.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local U = dofile "packages/tujian/test/helpers.lua"
local check, printf = H.check, H.printf

local room = H.newRoom{ scripted = true, seed = 11 }
local h = U.new(room, H)
local P = room.players

local PILE = "$role_carriage"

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

-- 模拟 QML DashboardModel.refreshPileCards：客户端 Self 视角下常驻显示的牌
-- （测试桩里全局 Self 与 ClientInstance 的玩家对象不是同一个，真实客户端里是同一个，故取后者）
local function cself() return ClientInstance:getPlayerById(Self.id) end
local function shownIds()
  local p = cself()
  return table.filter(p:getPile(PILE), function(id) return p:cardVisible(id) end)
end

H.run(room, function()
  local me = room:getPlayerById(Self.id)
  local other = table.find(P, function(p) return p ~= me end)
  local cme = ClientInstance:getPlayerById(me.id)

  h.step("放入辎：拥有者客户端可见", function()
    h.reset()
    equip(me, "role__wooden_ox")
    local id = hand(me, "slash")
    h.inTurn(me, function()
      h.auto(function() h.act(me, "role__wooden_ox_skill&", { id }, {}) end,
        { askToChoosePlayers = function() return {} end })
    end)
    check(table.contains(shownIds(), id), "pile card shown for the owner")
    check(not table.contains(cme:getCardIds("h"), id) and #cme:getCardIds("h") == #me:getCardIds("h"),
      "pile card is not counted as a handcard")
    -- 引擎的 handly_cards 也会给出这张牌（出牌时展开，可选）；界面按 cardId 去重
    local filter = Fk.skills["role__wooden_ox_skill&"]
    local handly = {}
    for _, f in ipairs(Fk:currentRoom().status_skills[FilterSkill] or {}) do
      local ids = f:handlyCardsFilter(cme)
      if ids then table.insertTable(handly, ids) end
    end
    check(table.contains(handly, id), "engine handly_cards include the pile card (expand_pile path)")
    printf("filter skill present: %s", tostring(filter ~= nil))

    -- 用掉辎里的牌：从显示中消失
    h.auto(function()
      room:useCard{ from = me, tos = { other }, card = Fk:getCardById(id), extraUse = true }
    end)
    check(not table.contains(shownIds(), id) and #cself():getPile(PILE) == 0, "used pile card disappears")
  end)

  h.step("木牛被拆：辎进弃牌堆，显示清空", function()
    h.reset()
    local ox = equip(me, "role__wooden_ox")
    local id = hand(me, "jink")
    h.inTurn(me, function()
      h.auto(function() h.act(me, "role__wooden_ox_skill&", { id }, {}) end,
        { askToChoosePlayers = function() return {} end })
    end)
    check(table.contains(shownIds(), id), "pile card shown before the ox is lost")
    h.auto(function()
      room:throwCard(ox, "test", me, other)
    end)
    check(#cself():getPile(PILE) == 0 and #shownIds() == 0, "ox discarded: nothing shown")
    check(room:getCardArea(id) == Card.DiscardPile, "ox discarded: pile card goes to discard")
  end)

  h.step("我把木牛给别人：从我这里消失，新主人可见", function()
    h.reset()
    equip(me, "role__wooden_ox")
    local id = hand(me, "peach")
    h.inTurn(me, function()
      h.auto(function() h.act(me, "role__wooden_ox_skill&", { id }, {}) end,
        { askToChoosePlayers = function() return { other } end })
    end)
    check(#cself():getPile(PILE) == 0 and #shownIds() == 0, "ox given away: nothing shown for me")
    check(table.contains(other:getPile(PILE), id) and other:cardVisible(id), "new owner holds and sees the pile")
    check(not me:cardVisible(id), "old owner no longer sees the pile card")
  end)

  h.step("别人把木牛给我：在我这里出现", function()
    h.reset()
    equip(other, "role__wooden_ox")
    local id = hand(other, "analeptic")
    h.inTurn(other, function()
      h.auto(function() h.act(other, "role__wooden_ox_skill&", { id }, {}) end,
        { askToChoosePlayers = function() return { me } end })
    end)
    check(table.contains(shownIds(), id), "ox received: the pile card is shown for me")
  end)

  h.step("别人的辎：我看不到（不显示）", function()
    h.reset()
    equip(other, "role__wooden_ox")
    local id = hand(other, "slash")
    h.inTurn(other, function()
      h.auto(function() h.act(other, "role__wooden_ox_skill&", { id }, {}) end,
        { askToChoosePlayers = function() return {} end })
    end)
    local cother = ClientInstance:getPlayerById(other.id)
    check(table.contains(cother:getPile(PILE), id) and not cself():cardVisible(id), "others' pile is hidden from me")
    check(#cself():getPile(PILE) == 0, "my own pile is empty")
  end)
end)
H.close(room)
H.finish("tujian ox ui")
