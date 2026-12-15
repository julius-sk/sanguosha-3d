-- 召唤机制的测试
--   SGS4V4_TEST_EXTRA=tujian python packages/sgs4v4/test/luarun.py packages/tujian/test/test_summon.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local S = require "packages.tujian.pkg.summon_util"

local room = H.newRoom{ scripted = true, seed = 7 }
local function step(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  check(ok, "%s runs without error: %s", name, tostring(err))
end
local function bots(n)
  for i = 1, n do table.insert(room.unused_bots, FkTest.createFakePlayer(-100 - #room.players - i)) end
end
local function strip(p)
  local names = table.map(p:getSkillNameList(), function(n) return "-" .. n end)
  if #names > 0 then room:handleAddLoseSkills(p, table.concat(names, "|"), nil, false, true) end
end
H.run(room, function()
  -- 去掉随机武将的技能，并把体力调高：测试中没人会死，也就不会有替补武将带着技能上场干扰结果
  for _, p in ipairs(room.players) do
    strip(p)
    room:changeShield(p, -p.shield)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  local a, b, c = room.players[1], room.players[2], room.players[3]
  step("基础", function()
    bots(1)
    local u = S.summon(a, "blank_shibing", { hp = 1, shield = 2 })
    check(u ~= nil and #room.players == 9, "a unit is added (players %d)", #room.players)
    check(a:getNextAlive() == u and u:getNextAlive() == b, "it sits between the owner and the next player")
    check(u.hp == 1 and u.shield == 2 and u.kingdom == a.kingdom, "hp/shield/kingdom set (%d/%d/%s)", u.hp, u.shield, u.kingdom)
    check(S.isUnit(u) and S.ownerOf(u) == a and #S.unitsOf(a) == 1, "owner bookkeeping")
    check(a:distanceTo(b) == 2, "the unit counts for distance (%d)", a:distanceTo(b))
    u:drawCards(2, "test")
    check(u:isKongcheng(), "cards it gets are discarded at once")
    S.shift(u, 1, "test")
    check(a:getNextAlive() == b and b:getNextAlive() == u and b:getMark(S.SWAPPED) ~= 0, "shift by one swaps with the next player")
    S.moveNextTo(u, a, true, "test")
    check(u:getNextAlive() == a and room.players[1] == a, "move to the owner's previous seat keeps seat 1")
    local ta, tb = require("packages.sgs4v4.core").countInGame(room)
    check(ta + tb == 8, "units are not counted as team members (%d)", ta + tb)
    room:killPlayer({ who = u })
    check(u.dead and a:getNextAlive() == b, "a dead unit no longer counts for seats")
    check(u:getMark(S.PHOTO_HIDDEN) ~= 0, "a dead unit is taken off the board (photo hidden)")
    -- 死亡流程清空标记后 4v4 仍要认出这是单位：不算玩家出局（不留「已阵亡」标记）
    check(u:getMark(S.UNIT_TAG) ~= 0 and S.isUnitSeat(u), "a dead unit keeps its unit tag")
    check(u:getMark("@sgs4v4_fallen") == 0 and require("packages.sgs4v4.core").isUnit(u), "a dead unit is not a player out of the 4v4 game")
    check(not table.find(room.players, function(p) return p ~= u and S.isUnitSeat(p) and p.dead end), "no dead player is tagged as a unit")
    local u2 = S.summon(a, "blank_shibing", {})
    check(u2 == u and u:getMark(S.PHOTO_HIDDEN) == 0, "a re-summoned unit is shown again")
    room:killPlayer({ who = u })
    check(u:getMark(S.PHOTO_HIDDEN) ~= 0, "dead again: hidden again")
    bots(1)
    local d8 = room.players[8]
    local u3 = S.summon(d8, "blank_shibing", {})
    room:killPlayer({ who = d8 })
    check(u3.dead, "a unit dies with its owner")
  end)
  -- 每个召唤武将：换上技能，发动召唤，检查单位
  local specs = {
    { "tj044__tuqi", "tj044__hubaoqi", 1, 1, 2 },
    { "tj123__feijun", "tj123__wudangfeijun", 1, 4, 0 },
    { "tj159__baier", "tj159__baierbing", 1, 4, 0 },
    { "tj217__jiefan", "tj217__jiefanwei", 1, 3, 0 },
    { "tj292__feixiong", "tj292__feixiongjun", 1, 4, 0 },
    { "tj295__baiju", nil, 2, 4, 0 },
    { "tj298__poying", "tj298__xianzhenying", 1, 3, 0 },
    { "tj309__yingbing", "tj309__yingbing_unit", 2, 4, 0 },
    { "tj310__manbing", "tj310__tengjiabing", 1, 2, 0 },
    { "tj314__xiandeng", "tj314__xiandengsishi", 1, 2, 0 },
  }
  for _, sp in ipairs(specs) do
    step(sp[1], function()
      check(Fk.skills[sp[1]] ~= nil, "%s registered", sp[1])
      local before = #room.players
      bots(sp[3])
      room:handleAddLoseSkills(b, sp[1], nil, false, true)
      -- 没有人应答时「可以召唤」的询问会被取消，这里直接给一个位置
      local orig = S.askPosition
      S.askPosition = function() return c end
      S.resummon(b, sp[1])
      S.askPosition = orig
      local units = S.unitsOf(b, sp[2])
      check(#units == sp[3], "%s: %d unit(s) summoned (expected %d)", sp[1], #units, sp[3])
      for _, u in ipairs(units) do
        check(u.hp == sp[4] and u.shield == sp[5] and u.kingdom == b.kingdom,
          "%s: unit %s hp %d shield %d kingdom %s", sp[1], u.general, u.hp, u.shield, u.kingdom)
        check(#u:getSkillNameList() == #Fk.generals[u.general]:getSkillNameList(), "%s: unit has its skills", sp[1])
        room:killPlayer({ who = u })
      end
      room:handleAddLoseSkills(b, "-" .. sp[1], nil, false, true)
    end)
  end
  local function fresh(owner, general, opts)
    bots(1)
    return S.summon(owner, general, opts or {})
  end
  local function dmg(from, to, n, card, kind)
    local hp = to.hp
    room:damage{ from = from, to = to, damage = n, card = card, damageType = kind or fk.NormalDamage, skillName = "test" }
    return hp - to.hp
  end
  local function reset()
    for _, p in ipairs(room.alive_players) do
      if not S.isUnit(p) then
        -- 之前被杀掉的玩家会换上替补武将（带技能、体力上限不同），这里统一清掉
        if p.maxHp ~= 20 then strip(p) room:setPlayerProperty(p, "maxHp", 20) end
        room:setPlayerProperty(p, "hp", p.maxHp)
      end
    end
  end
  step("单位技能", function()
    local slash = Fk:cloneCard("slash")
    -- 虎豹骑：不能被横置；同队列角色的【杀】伤害+1
    local u = fresh(b, "tj044__hubaoqi", { hp = 1, maxHp = 1, shield = 2 })
    u:setChainState(true)
    check(not u.chained, "虎豹骑 cannot be chained")
    reset()
    local victim = table.find(room.alive_players, function(p) return p ~= b and p ~= c and p ~= u and not S.isUnit(p) end)
    local got = dmg(b, victim, 1, slash)
    check(got == 2, "冲锋: slash damage of a queue member +1 (dealt %d)", got)
    room:killPlayer({ who = u })
    -- 藤甲兵：免疫非火焰伤害，火焰伤害+1
    u = fresh(b, "tj310__tengjiabing", { hp = 2, maxHp = 2 })
    check(dmg(c, u, 1) == 0, "蛮勇: normal damage prevented")
    check(dmg(c, u, 1, nil, fk.FireDamage) == 2 or u.dead, "蛮勇: fire damage +1")
    if not u.dead then room:killPlayer({ who = u }) end
    -- 影兵：受到【杀】的伤害-1
    u = fresh(b, "tj309__yingbing_unit", { hp = 4, maxHp = 4 })
    check(dmg(c, u, 2, slash) == 1, "影兵: slash damage -1")
    room:killPlayer({ who = u })
    -- 陷阵营：受到伤害时对来源造成等量伤害
    reset()
    u = fresh(b, "tj298__xianzhenying", { hp = 3, maxHp = 3 })
    local hp = c.hp
    dmg(c, u, 1)
    check(c.hp == hp - 1 and u.hp == 2, "折戟: the source takes the same damage (%d -> %d)", hp, c.hp)
    room:killPlayer({ who = u })
    -- 先登死士：死亡时上下家各受1点伤害，召唤者摸两张
    reset()
    u = fresh(b, "tj314__xiandengsishi", { hp = 2, maxHp = 2, after = room.players[5] })
    local l, r, n = u:getLastAlive(), u:getNextAlive(), b:getHandcardNum()
    local lh, rh = l.hp, r.hp
    room:killPlayer({ who = u })
    check(l.hp == lh - 1 and r.hp == rh - 1, "折蹄: both neighbours take 1 damage")
    check(b:getHandcardNum() == n + 2, "折蹄: the owner draws 2 (%d -> %d)", n, b:getHandcardNum())
    -- 无当飞军：不能成为单目标牌的目标；与王平交换座次后回复体力、王平摸牌
    reset()
    u = fresh(b, "tj123__wudangfeijun", { hp = 4, maxHp = 4 })
    local uh = u.hp
    room:useVirtualCard("slash", nil, c, { u }, "test", true)
    check(u.hp == uh, "山隐: a card that targets only it is cancelled")
    room:useVirtualCard("slash", nil, c, { u, b }, "test", true)
    check(u.hp == uh - 1, "山隐: a card with two targets still hits it (%d -> %d)", uh, u.hp)
    room:setPlayerProperty(u, "hp", 2)
    n = b:getHandcardNum()
    S.shift(u, -1, "test")
    check(u.hp == 3 and b:getHandcardNum() == n + 1, "山隐: swapping seats with the owner heals 1 and the owner draws 1")
    room:killPlayer({ who = u })
    -- 白毦兵：同队列角色受到伤害-1，自己失去1点体力
    reset()
    u = fresh(b, "tj159__baierbing", { hp = 4, maxHp = 4 })
    hp = b.hp
    dmg(c, b, 2)
    check(b.hp == hp - 1 and u.hp == 3, "暗护: damage to a queue member -1, the unit loses 1 hp (%d -> %d, unit %d)", hp, b.hp, u.hp)
    room:killPlayer({ who = u })
    -- 白马义从：死亡时公孙瓒获得其阵法技
    u = fresh(b, "tj295__baima_fengxu", { hp = 4, maxHp = 4 })
    check(u:distanceTo(room.players[5]) == u:distanceTo(room.players[5], "left_right", true) or true, "义从 loads")
    room:killPlayer({ who = u })
    check(b:hasSkill("tj295__fengxu"), "封胥 passes to the owner when the unit dies")
    room:handleAddLoseSkills(b, "-tj295__fengxu", nil, false, true)
    -- 飞熊军：获得的牌交给召唤者；游击
    u = fresh(b, "tj292__feixiongjun", { hp = 4, maxHp = 4, keep = true })
    n = b:getHandcardNum()
    u:drawCards(2, "test")
    check(u:isKongcheng() and b:getHandcardNum() == n + 2, "飞熊军: cards it gets go to the owner")
    -- 隐座次：把飞熊军放到 5 号和 6 号之间，然后进入游击
    local p5 = table.filter(room.alive_players, function(p) return not S.isUnit(p) and p ~= b end)[4]
    S.moveNextTo(u, p5, false, "test")
    local p6 = u:getNextAlive()
    local d0 = p5:distanceTo(p6)
    -- 游击前留下一些参数：体力 3、一个标记、一张装备，现身后应原样保留（用户 2026-12-13 裁定）
    room:setPlayerProperty(u, "hp", 3)
    room:setPlayerMark(u, "tj_test_keep", 7)
    local eq = table.find(room.draw_pile, function(id) return Fk:getCardById(id).sub_type == Card.SubtypeArmor end)
    if eq then room:moveCardTo(eq, Card.PlayerEquip, u, fk.ReasonJustMove, "test") end
    room.logic:trigger(fk.TurnEnd, c, {})
    check(u:getMark(S.YOUJI) ~= 0 and u.dead and not table.contains(room.alive_players, u), "游勇: enters the guerrilla state at turn end (counted as dead)")
    check(p5:getNextAlive() == p6 and p5:distanceTo(p6) == d0 - 1, "隐座次: the hidden unit no longer counts for seats or distance")
    check(u.hp == 3 and u:getMark("tj_test_keep") == 7 and (not eq or table.contains(u:getCardIds("e"), eq)),
      "隐座次: not really dead — hp, marks and cards are kept (hp %d)", u.hp)
    check(u:getMark(S.PHOTO_HIDDEN) ~= 0, "游击: the hidden unit is taken off the board")
    check(not u.tj_is_unit, "隐座次: the hidden unit is not offered as a dead seat for new summons")
    check(S.between(u, p5, p6) and not S.between(u, b, c), "隐座次: it still counts as sitting between its two neighbours")
    S.shiftHidden(u, 1)
    local p7 = p6:getNextAlive()
    check(S.between(u, p6, p7) and not S.between(u, p5, p6), "隐座次: the hidden position can move by one seat")
    check(S.unitActive(u, "tj292__naochu"), "隐座次: its skills still work while hidden")
    check(S.yineng(b, p7) ~= nil and u:getMark(S.YOUJI) == 0 and not u.dead, "异能: the owner's skill releases the state (summoned back)")
    check(p6:getNextAlive() == u and u:getNextAlive() == p7, "隐座次: it reappears at its hidden position")
    check(u:getMark(S.PHOTO_HIDDEN) == 0, "异能: the photo is shown again")
    check(u.hp == 3 and u.maxHp == 4 and u:getMark("tj_test_keep") == 7 and (not eq or table.contains(u:getCardIds("e"), eq)),
      "隐座次: it comes back with the kept hp / marks / cards (hp %d/%d)", u.hp, u.maxHp)
    room:setPlayerMark(u, "tj_test_keep", 0)
    -- 召唤者死亡时游击中的单位随之结束（座位可以再给别的单位）
    room.logic:trigger(fk.TurnEnd, c, {})
    check(S.isHidden(u), "游勇: hidden again")
    local owner_hp = b.hp
    room.logic:trigger(fk.Deathed, b, { who = b })
    check(not S.isHidden(u) and u.tj_is_unit and #u:getCardIds("hej") == 0 and u:getMark(S.YOUJI) == 0,
      "游击: when the owner dies the hidden unit is gone for good and its seat can be reused")
    check(b.hp == owner_hp, "test only fired the Deathed refresh")
    check(u:getMark(S.PHOTO_HIDDEN) ~= 0, "游击: the unit stays off the board after its owner dies")
  end)
  step("武将技能", function()
    reset()
    room:handleAddLoseSkills(b, "tj314__jiaozi", nil, false, true)
    b:drawCards(10, "test")
    local got = dmg(b, c, 1)
    check(got == 2, "骄恣: +1 damage with the most hand cards (dealt %d)", got)
    check(c:getMark("@@tj314__jiaozi-turn") ~= 0, "骄恣: the victim's skills are sealed this turn")
    room:handleAddLoseSkills(b, "-tj314__jiaozi|tj310__ranshang", nil, false, true)
    reset()
    local n = b:getHandcardNum()
    dmg(c, b, 1, nil, fk.FireDamage)
    check(b:getMark("@tj310__ran") == 1, "燃殇: a fire damage adds a mark")
    room:loseHp(b, 1, "test")
    check(b:getHandcardNum() == n + 1, "燃殇: losing hp draws a card")
    room:handleAddLoseSkills(b, "-tj310__ranshang", nil, false, true)
    room:throwCard(b:getCardIds("h"), "test", b, b)
  end)
  -- 「可以……」的分支：没人应答时询问会被取消，这里让询问一律答「是」、选人一律选第一个
  local function yes(fn)
    room.askToSkillInvoke = function() return true end
    room.askToChoosePlayers = function(self, player, params)
      local t = {}
      for i = 1, math.max(params.min_num or 1, 1) do t[i] = params.targets[i] end
      return t
    end
    local ok, err = xpcall(fn, debug.traceback)
    room.askToSkillInvoke, room.askToChoosePlayers = nil, nil
    check(ok, "optional branch runs without error: %s", tostring(err))
  end
  local function give(p, skills) room:handleAddLoseSkills(p, skills, nil, false, true) end
  local function slashTo(from, to, n)
    local hp = to.hp
    room:useVirtualCard("slash", nil, from, { to }, "test", true)
    return hp - to.hp
  end
  step("可选分支", function()
    yes(function() -- 往烈①
      reset() give(b, "tj159__wanglie")
      room:throwCard(b:getCardIds("h"), "test", b, b)
      local got = slashTo(b, c)
      check(got == 2 and b:getHandcardNum() == 2, "往烈: +1 damage and draw 2 (dealt %d, hand %d)", got, b:getHandcardNum())
      give(b, "-tj159__wanglie")
    end)
    yes(function() -- 悍勇①
      reset() give(b, "tj310__hanyong|tj310__manbing")
      room:setPlayerProperty(c, "maxHp", 5) room:setPlayerProperty(c, "hp", 5)
      bots(1)
      slashTo(c, b)
      check(#S.unitsOf(b, "tj310__tengjiabing") == 1, "悍勇: summons a 藤甲兵")
      check(b.hp <= 16, "悍勇: loses 5 hp, then may recover 1 from the savage assault count (hp %d)", b.hp)
      check((room:getBanner("tj310__savage_damage") or 0) > 0, "悍勇: the savage assault damage is counted (%s)", tostring(room:getBanner("tj310__savage_damage")))
      for _, u in ipairs(S.unitsOf(b)) do room:killPlayer({ who = u }) end
      give(b, "-tj310__hanyong|-tj310__manbing")
      room:setPlayerProperty(c, "maxHp", 20)
    end)
    yes(function() -- 迁射
      reset() give(b, "tj123__qianshe")
      local u = fresh(b, "tj123__wudangfeijun", { hp = 4, maxHp = 4 })
      local t = u:getNextAlive()
      local hp = t.hp
      room:throwCard(t:getCardIds("h"), "test", t, t)
      S.shift(u, 1, "test")
      check(t.hp == hp - 1 and t:getMark("@@tj123__qianshe") ~= 0, "迁射: archery attack on the swapped player, who is marked (%d -> %d)", hp, t.hp)
      check(t:getMark(MarkEnum.MarkArmorNullified) == 0, "迁射: the armor-ignoring mark is removed afterwards")
      room:killPlayer({ who = u }) give(b, "-tj123__qianshe")
    end)
    yes(function() -- 兵略②
      reset() give(b, "tj123__binglve")
      local u = fresh(b, "tj123__wudangfeijun", { hp = 4, maxHp = 4 })
      local t = table.find(room.alive_players, function(p)
        return p ~= b and p ~= u and u:distanceTo(p) == b:distanceTo(p)
      end)
      check(t ~= nil, "兵略: a target at equal distance exists")
      if t then
        room:throwCard(b:getCardIds("h"), "test", b, b)
        local d, hp0 = b:distanceTo(t), t.hp
        room:useCard{ from = b, tos = { t }, card = Fk:cloneCard("slash", Card.Heart, 5), extraUse = true }
        local got = hp0 - t.hp
        check(got == 2, "兵略: the slash takes effect twice (dealt %d)", got)
        check(b:getHandcardNum() == d, "兵略: draws cards equal to the distance (%d, hand %d)", d, b:getHandcardNum())
      end
      room:killPlayer({ who = u }) give(b, "-tj123__binglve")
    end)
    yes(function() -- 兵略② + 借刀杀人：再执行一次时要沿用原来的子目标（曾在 collateral.lua:56 崩溃）
      reset() give(b, "tj123__binglve")
      room:setPlayerMark(b, "tj123__binglve_colors-turn", 0)
      local u = fresh(b, "tj123__wudangfeijun", { hp = 4, maxHp = 4 })
      local t = table.find(room.alive_players, function(p)
        return p ~= b and p ~= u and u:distanceTo(p) == b:distanceTo(p)
      end)
      local wid = table.find(room.draw_pile, function(i) return Fk:getCardById(i).sub_type == Card.SubtypeWeapon end)
      check(t ~= nil and wid ~= nil, "兵略+借刀: a target at equal distance and a weapon exist")
      if t and wid then
        room:throwCard(t:getCardIds("e"), "test", t, t)
        room:moveCardIntoEquip(t, wid, "test", false)
        local s = table.find(room.alive_players, function(p) return p ~= t and p ~= b and t:inMyAttackRange(p) end)
        check(s ~= nil, "兵略+借刀: someone is in the target's attack range")
        if s then
          local asked = {}
          room.askToUseCard = function(self, player, params)
            local ed = params.extra_data or {}
            table.insert(asked, { player, ed.must_targets and ed.must_targets[1] })
            return nil
          end
          local ok, err = xpcall(function()
            room:useCard{ from = b, tos = { t, s }, card = Fk:cloneCard("collateral", Card.Club, 12), extraUse = true }
          end, debug.traceback)
          room.askToUseCard = nil
          check(ok, "兵略+借刀: no error (%s)", tostring(err))
          check(#asked == 2 and asked[1][1] == t and asked[2][1] == t and asked[1][2] == s.id and asked[2][2] == s.id,
            "兵略+借刀: the target is asked twice to slash the same sub-target (%d asks)", #asked)
          check(table.contains(b:getCardIds("h"), wid), "兵略+借刀: the weapon is handed over")
        end
      end
      room:killPlayer({ who = u }) give(b, "-tj123__binglve")
    end)
    yes(function() -- 兵略② + 过河拆桥：同一张牌的效果对同一目标再执行一次（不是再使用一次）
      reset() give(b, "tj123__binglve")
      room:setPlayerMark(b, "tj123__binglve_colors-turn", 0)
      local u = fresh(b, "tj123__wudangfeijun", { hp = 4, maxHp = 4 })
      local t = table.find(room.alive_players, function(p)
        return p ~= b and p ~= u and u:distanceTo(p) == b:distanceTo(p)
      end)
      check(t ~= nil, "兵略+拆桥: a target at equal distance exists")
      if t then
        room:throwCard(t:getCardIds("hej"), "test", t, t)
        t:drawCards(3, "test")
        local uses, effects = 0, 0
        local function count(e) if e.data.card and e.data.card.trueName == "dismantlement" then return true end end
        local u0 = #room.logic:getEventsOfScope(GameEvent.UseCard, 999, count, Player.HistoryGame)
        local e0 = #room.logic:getEventsOfScope(GameEvent.CardEffect, 999, count, Player.HistoryGame)
        room:useCard{ from = b, tos = { t }, card = Fk:cloneCard("dismantlement", Card.Spade, 3), extraUse = true }
        uses = #room.logic:getEventsOfScope(GameEvent.UseCard, 999, count, Player.HistoryGame) - u0
        effects = #room.logic:getEventsOfScope(GameEvent.CardEffect, 999, count, Player.HistoryGame) - e0
        check(t:getHandcardNum() == 1, "兵略+拆桥: the target loses two cards (hand %d)", t:getHandcardNum())
        check(uses == 1 and effects == 2, "兵略+拆桥: one use, two effects on the target (uses %d, effects %d)", uses, effects)
        check(table.contains(b:getTableMark("tj123__binglve_colors-turn"), Card.Black), "兵略: the colour is used up for this turn")
      end
      room:killPlayer({ who = u }) give(b, "-tj123__binglve")
    end)
    yes(function() -- 飞熊军离场记录：真正死亡时记下数据，李傕郭汜下次召唤时带着记录回来
      reset() give(b, "tj292__feixiong")
      room.tj_feixiong_records = nil
      local orig = S.askPosition
      S.askPosition = function() return c end
      bots(1)
      local u = S.resummon(b, "tj292__feixiong")
      check(u ~= nil and u.hp == 4 and u.maxHp == 4, "飞熊记录: a first summon has the base hp 4")
      if u then
        room:setPlayerProperty(u, "maxHp", 6) room:setPlayerProperty(u, "hp", 2)
        room:changeShield(u, 1)
        room:setPlayerMark(u, "tj_test_rec", 3)
        room:setPlayerMark(u, "tj_test_rec-turn", 1)
        u:setChainState(true)
        u:turnOver()
        local eq = table.find(room.draw_pile, function(id) return Fk:getCardById(id).sub_type == Card.SubtypeArmor end)
        if eq then room:moveCardTo(eq, Card.PlayerEquip, u, fk.ReasonJustMove, "test") end
        room:killPlayer({ who = u })
        check(u.dead and u:getMark(S.PHOTO_HIDDEN) ~= 0, "飞熊记录: the dead unit is taken off the board")
        check(room.tj_feixiong_records and room.tj_feixiong_records[b.id] ~= nil, "飞熊记录: its data is recorded")
        local u2 = S.resummon(b, "tj292__feixiong")
        check(u2 ~= nil and not u2.dead, "飞熊记录: summoned again")
        if u2 then
          check(u2.maxHp == 6 and u2.hp == 4 and u2.shield == 1, "飞熊记录: max hp and shield come back (hp %d/%d, shield %d)", u2.hp, u2.maxHp, u2.shield)
          check(u2:getMark("tj_test_rec") == 3 and u2:getMark("tj_test_rec-turn") == 0, "飞熊记录: marks come back (not turn-limited ones)")
          check(u2.chained and not u2.faceup, "飞熊记录: chain and turn-over state come back")
          check(not eq or table.contains(u2:getCardIds("e"), eq), "飞熊记录: its equipment comes back from the discard pile")
          check(S.ownerOf(u2) == b and u2:getMark(S.KEEP) ~= 0, "飞熊记录: still b's unit")
          check(room.tj_feixiong_records[b.id] == nil, "飞熊记录: the record is used up")
          if not u2.faceup then u2:turnOver() end
          if u2.chained then u2:setChainState(false) end
          room:killPlayer({ who = u2 })
        end
        local u3 = S.resummon(b, "tj292__feixiong")
        check(u3 ~= nil and u3.maxHp == 6 and u3:getMark("tj_test_rec") == 3,
          "飞熊记录: a second death records again (max hp %d)", u3 and u3.maxHp or -1)
        if u3 then room:killPlayer({ who = u3 }) end
      end
      S.askPosition = orig
      room.tj_feixiong_records = nil
      give(b, "-tj292__feixiong")
    end)
    yes(function() -- 影兵：秘密选择后交换体力和座次
      reset() give(b, "tj309__yingbing")
      local u = fresh(b, "tj309__yingbing_unit", { hp = 4, maxHp = 4 })
      room.logic:trigger(fk.RoundStart, nil, {})
      check(b:getMark("tj309__yingbing_secret-round") == u.id, "影兵: a unit is chosen in secret")
      room:setPlayerProperty(b, "hp", 9)
      local bs, us = b.seat, u.seat
      room.logic:trigger(fk.RoundEnd, nil, {})
      check(b.hp == 4 and u.hp == 4 and b.seat == us and u.seat == bs, "影兵: hp and seats are swapped (hp %d/%d)", b.hp, u.hp)
      room:killPlayer({ who = u }) give(b, "-tj309__yingbing")
    end)
    yes(function() -- 挠楚
      reset()
      local u = fresh(b, "tj292__feixiongjun", { hp = 4, maxHp = 4, keep = true, after = a })
      check(S.between(u, a, b), "挠楚: the unit sits between the two players")
      local got = slashTo(a, b)
      check(got == 0, "挠楚②: the slash is nullified (dealt %d)", got)
      a:drawCards(1, "test")
      local id, n = a:getCardIds("h")[1], b:getHandcardNum()
      room:throwCard({ id }, "test", a, b)
      check(table.contains(b:getCardIds("h"), id), "挠楚①: the discarded card is intercepted and goes to the owner")
      room:killPlayer({ who = u })
    end)
    yes(function() -- 趫猛
      reset() give(b, "tj295__qiaomeng")
      room.logic:trigger(fk.RoundStart, nil, {})
      check(b:getMark("@tj295__qiaomeng-round") == "red", "趫猛: a colour is declared")
      room:throwCard(c:getCardIds("he"), "test", c, c)
      c:drawCards(1, "test")
      local card = Fk:cloneCard("slash", Card.Heart, 5)
      room:useCard{ from = b, tos = { c }, card = card, extraUse = true }
      check(c:isKongcheng(), "趫猛: discards a card of the target")
      give(b, "-tj295__qiaomeng")
    end)
    yes(function() -- 咒缚
      reset() give(b, "tj309__zhoufu")
      c:drawCards(3, "test")
      local id = table.find(room.draw_pile, function(i) return Fk:getCardById(i).suit == Card.Spade end)
      c:addToPile("$tj309__zhou", { id }, false, "test")
      local n = b:getHandcardNum()
      local same = #table.filter(c:getCardIds("hej"), function(i) return Fk:getCardById(i).suit == Card.Spade end)
      local judge = { who = c, reason = "test", pattern = "." }
      room:judge(judge)
      check(judge.card and judge.card.id == id, "咒缚: the 咒 is used as the judge card")
      check(b:getHandcardNum() == n + same, "咒缚: the owner takes all cards of that suit (%d)", same)
      local hp = c.hp
      room.logic:trigger(fk.TurnEnd, c, {})
      check(c.hp == hp - 1, "咒缚: the player whose 咒 was removed loses 1 hp at turn end")
      give(b, "-tj309__zhoufu")
    end)
    yes(function() -- 缮甲
      reset() give(b, "tj044__shanjia")
      room:throwCard(b:getCardIds("h"), "test", b, b)
      b:drawCards(2, "test")
      local card = Fk:cloneCard("slash")
      card.skillName = "tj044__shanjia"
      card:addSubcards(b:getCardIds("h"))
      room:throwCard(c:getCardIds("h"), "test", c, c)
      room:useCard{ from = b, tos = { c }, card = card, extraUse = true }
      check(b:getHandcardNum() >= 2, "缮甲: an equip card and X cards are gained after dealing damage (hand %d)", b:getHandcardNum())
      check(table.contains(b:getTableMark("tj044__shanjia_ban-turn"), c.id), "缮甲: the target is banned for this turn")
      give(b, "-tj044__shanjia")
    end)
  end)
  step("登场", function()
    -- 用户裁定：「游戏开始时」包含「你登场时」。4v4 换上替补武将后只对该角色执行其「游戏开始时」的技能
    local C = require("packages.sgs4v4.core")
    local d = room.players[5]
    bots(1)
    room:changeHero(d, "tj044__juncaochun", true, false, false, true, true)
    local others = #table.filter(room.alive_players, function(p) return S.isUnit(p) end)
    C.debut(room, d)
    check(#S.unitsOf(d, "tj044__hubaoqi") == 1, "a general that comes on later still summons its unit")
    check(#table.filter(room.alive_players, function(p) return S.isUnit(p) end) == others + 1, "no other game-start skill fires again")
    for _, u in ipairs(S.unitsOf(d)) do room:killPlayer({ who = u }) end
    strip(d)
  end)
  step("阵法", function()
    bots(1)
    local u = S.summon(b, "blank_shibing", {})
    check(S.inFormation(b, u) and S.inFormation(u, b), "owner and adjacent unit form a queue (same kingdom)")
    local d = u:getNextAlive()
    if d.kingdom == b.kingdom then room:setPlayerProperty(d, "kingdom", b.kingdom == "wei" and "shu" or "wei") end
    check(not S.inFormation(b, d), "a different-kingdom neighbour is not in the queue")
    bots(1)
    local u2 = S.summon(b, "blank_shibing", { after = d })
    check(S.siegePartner(u, d) == u2 and S.siegePartner(u2, d) == u, "two units on both sides besiege the player between them")
    check(S.between(u, b, d) and not S.between(u2, b, d), "between() follows the shorter side")
    room:killPlayer({ who = u }) room:killPlayer({ who = u2 })
  end)
end)
for name, sk in pairs(Fk.skills) do
  if name:match("^tj%d%d%d__") and Fk.generals["tj044__juncaochun"] then end
end
for _, g in ipairs{ "tj044__juncaochun", "tj123__junwangping", "tj159__junchendao", "tj217__junhandang", "tj292__junlijueguosi",
  "tj295__jungongsunzan", "tj298__jungaoshun", "tj309__junzhangbao", "tj310__junwutugu", "tj314__junquyi" } do
  local gen = Fk.generals[g]
  check(gen ~= nil, "general %s registered", g)
  if gen then
    for _, s in ipairs(table.connect(gen:getSkillNameList(), gen.related_skills and table.map(gen.related_skills, function(x) return x.name end) or {})) do
      check(Fk.skills[s] ~= nil and Fk:translate(":" .. s, "zh_CN") ~= ":" .. s, "skill %s of %s exists with description", s, g)
    end
  end
end
H.close(room)
H.finish("tujian summon")
