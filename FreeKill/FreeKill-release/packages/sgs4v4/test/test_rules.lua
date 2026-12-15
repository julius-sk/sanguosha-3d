-- SPDX-License-Identifier: GPL-3.0-or-later
-- Scripted scenarios in real rooms: reveal on death, forced swap, quota,
-- out of the game, kill reward, win check, swap timing, explicit picks.
--   python packages/sgs4v4/test/luarun.py packages/sgs4v4/test/test_rules.lua
local H = dofile "packages/sgs4v4/test/harness.lua"
local U, C, check, printf = H.U, H.C, H.check, H.printf

local function hand(p) return #p:getCardIds("h") end
local function clientOf(id) return ClientInstance:getPlayerById(id) end

--- Deal lethal damage from killer to victim inside the room; returns how
--- many cards the killer gained.
--- Every player's general skills are stripped first, and the victim's
--- equipment is removed, so the death and the reward are deterministic
--- (a random general could heal out of dying, draw on a kill, or an armor
--- such as 护心镜 could block the damage). Skills the test granted on purpose
--- (not part of a general) are kept.
local function kill(room, victim, killer)
  for _, p in ipairs(room.players) do
    local strip = {}
    for _, g in ipairs{ p.general, p.deputyGeneral } do
      local gen = g and g ~= "" and Fk.generals[g]
      if gen then
        for _, s in ipairs(gen:getSkillNameList(true)) do
          if p:hasSkill(s, true, true) then table.insert(strip, "-" .. s) end
        end
      end
    end
    if #strip > 0 then
      H.run(room, function()
        room:handleAddLoseSkills(p, table.concat(strip, "|"), nil, false, true)
      end)
    end
  end
  local equips = victim:getCardIds("e")
  if #equips > 0 then
    H.run(room, function()
      room:moveCardTo(equips, Card.DiscardPile, nil, fk.ReasonJustMove)
    end)
  end
  local before = killer and hand(killer) or 0
  H.run(room, function()
    room:damage{ from = killer, to = victim, damage = victim.hp + victim.shield }
  end)
  return killer and (hand(killer) - before) or 0
end

local function lastDeath() return H.rec.deaths[#H.rec.deaths] end

------------------------------------------------------------------------
printf("--- scenario 1: reveal, swap, quota, out, reward, lord out -> team B wins")
do
  local room, rec = H.newRoom{ scripted = true, seed = 11 }
  local st = C.getState(room)
  local lord = H.byRole(room, "lord")[1]
  local renegade = H.byRole(room, "renegade")[1]
  local L, R = H.byRole(room, "loyalist"), H.byRole(room, "rebel")

  -- S1: rebel R1 kills loyalist L1 at 4v4
  local l1_old, l1_backup = L[1].general, st.backup[L[1].id]
  check(not L[1].role_shown and not R[1].role_shown, "S1 roles hidden before")
  -- give L1 some equipment / judge cards / marks to prove they get cleared
  H.run(room, function()
    local equip = table.find(room.draw_pile, function(id) return Fk:getCardById(id).type == Card.TypeEquip end)
    room:moveCardIntoEquip(L[1], equip, "test", true)
    room:setPlayerMark(L[1], "@test_mark", 3)
    room:handleAddLoseSkills(L[1], "wusheng", nil, false, true)
  end)
  check(#L[1]:getCardIds("e") == 1, "S1 victim has an equip before dying")
  local gain = kill(room, L[1], R[1])
  check(L[1].role_shown and R[1].role_shown, "S1 victim and killer revealed (server)")
  check(clientOf(L[1].id).role_shown and clientOf(R[1].id).role_shown, "S1 victim and killer revealed (client)")
  check(not R[2].role_shown and renegade.role_shown, "S1 bystanders stay hidden (the renegade leader is public from the start)")
  check(lastDeath().will_swap and #rec.swaps == 1, "S1 forced swap happened")
  check(not L[1].dead and L[1].general == l1_backup, "S1 backup %s on the field", l1_backup)
  check(clientOf(L[1].id).general == l1_backup and not clientOf(L[1].id).dead, "S1 client sees the new general alive")
  check(L[1]:getMark("@test_mark") == 0 and #L[1]:getCardIds("ej") == 0, "S1 marks/equips cleared")
  check(l1_backup == "guanyu" or not L[1]:hasSkill("wusheng", true, true), "S1 acquired skill removed")
  check(L[1]:getMark("@sgs4v4_fallen") == l1_old, "S1 fallen general recorded")
  check(st.quota.A == 1 and st.quota.B == 2, "S1 quota A 2->1")
  check(ClientInstance:getBanner("@sgs4v4_quota_a") == "1", "S1 quota banner updated on client")
  check(gain == 2, "S1 kill reward at 4v4 = 0+2 (got %d)", gain)
  check(#H.logsOfType(rec, "#Sgs4v4Swap") == 1 and #H.logsOfType(rec, "#Sgs4v4QuotaUsed") == 1, "S1 logs")

  -- S2: loyalist L2 kills rebel R1
  gain = kill(room, R[1], L[2])
  check(not R[1].dead and st.quota.B == 1 and gain == 2 and L[2].role_shown, "S2 rebel swapped, quota B 2->1, reward 2")

  -- S3: R2 kills L1 again: no backup left -> out; killer's side ahead 4v3 -> max(2-1, 0) = 1
  gain = kill(room, L[1], R[2])
  check(L[1].dead and not lastDeath().will_swap and st.quota.A == 1, "S3 no backup -> out, quota untouched")
  check(#H.logsOfType(rec, "#Sgs4v4Out") == 1, "S3 out log")
  check(gain == 1, "S3 reward, killer's side ahead 4v3 = 2-1 (got %d)", gain)
  check(not room.game_finished, "S3 a loyalist out does not end the game")

  -- S4: R2 kills L2 (backup + quota 1) -> swap, quota A 0; still 4v3 -> 1
  gain = kill(room, L[2], R[2])
  check(not L[2].dead and st.quota.A == 0 and gain == 1, "S4 swap, quota A 1->0, reward 1 (got %d)", gain)
  check(ClientInstance:getBanner("@sgs4v4_quota_a") == "0", "S4 banner shows 0")

  -- S5: R3 kills L3 (has backup, team quota exhausted) -> out; killer's side ahead 4v2 -> max(2-2, 0) = 0
  check(st.backup[L[3].id] ~= nil, "S5 victim still owns a backup")
  gain = kill(room, L[3], R[3])
  check(L[3].dead and not lastDeath().will_swap, "S5 quota exhausted -> out")
  check(#H.logsOfType(rec, "#Sgs4v4OutNoQuota") == 1, "S5 out-no-quota log")
  check(gain == 0, "S5 reward, killer's side ahead 4v2 = 0 (got %d)", gain)
  check(#H.logsOfType(rec, "#Sgs4v4KillReward") == 5, "S5 a reward of 0 is still logged")

  -- S6: teammate kill by a non-leader: R2 kills R3 -> R3 swaps, no reward, no penalty
  local r2_cards = #R[2]:getCardIds("he")
  gain = kill(room, R[3], R[2])
  check(not R[3].dead and st.quota.B == 0, "S6 teammate victim swaps, quota B 1->0")
  check(gain == 0 and #R[2]:getCardIds("he") == r2_cards, "S6 teammate kill: no reward, no penalty")

  -- S7: death without a killer (hp loss)
  local draws_before = #rec.draws
  H.run(room, function() room:loseHp(R[1], R[1].hp, "test") end)
  check(R[1].dead and lastDeath().killer == nil, "S7 death without killer -> out (no backup)")
  check(#rec.draws == draws_before, "S7 nobody draws")
  check(not room.game_finished, "S7 game goes on")

  -- S8: the lord dies: backup but no quota -> lord out -> team B wins
  check(st.backup[lord.id] ~= nil and st.quota.A == 0, "S8 precondition")
  kill(room, lord, renegade)
  check(lord.dead and room.game_finished, "S8 lord out ends the game")
  check(rec.winners == "renegade+rebel", "S8 winners = %s", tostring(rec.winners))
  check(renegade.role_shown, "S8 killer (renegade) revealed")
  H.close(room)
end

------------------------------------------------------------------------
printf("--- scenario 2: lord swaps and the game goes on; renegade out -> team A wins")
do
  local room, rec = H.newRoom{ scripted = true, seed = 22 }
  local st = C.getState(room)
  local lord = H.byRole(room, "lord")[1]
  local renegade = H.byRole(room, "renegade")[1]
  local R = H.byRole(room, "rebel")
  local backup = st.backup[lord.id]
  local gain = kill(room, lord, R[1])
  check(not room.game_finished and not lord.dead and lord.general == backup, "lord's backup comes on, no game over")
  check(lord.maxHp == Fk.generals[backup].maxHp + 1 and lord.hp == lord.maxHp, "lord backup keeps the +1 hp (%d/%d)", lord.hp, lord.maxHp)
  for _, s in ipairs(Fk.generals[backup]:getSkillNameList(true)) do
    check(lord:hasSkill(s, true, true), "lord backup has skill %s (lord skills included)", s)
  end
  check(gain == 2, "killing the lord (who swaps) at 4v4 still rewards 2")
  -- renegade: first death swaps, second is final
  kill(room, renegade, lord)
  check(not room.game_finished and not renegade.dead and st.quota.B == 1, "renegade swaps once")
  kill(room, renegade, lord)
  check(renegade.dead and room.game_finished and rec.winners == "lord+loyalist",
    "renegade out -> team A wins (%s)", tostring(rec.winners))
  local summary_winner_ok = true
  for _, p in ipairs(room.players) do
    check(p.role_shown, "all roles public after game over")
  end
  H.close(room)
end

------------------------------------------------------------------------
printf("--- scenario 3: swap timing (after the killing damage), direct kill, death in own turn")
do
  local room, rec = H.newRoom{ scripted = true, seed = 33 }
  local st = C.getState(room)
  local L, R = H.byRole(room, "loyalist"), H.byRole(room, "rebel")

  -- probe: is the victim still dead when the engine fires fk.Damaged?
  local seen = {}
  local probe = TriggerSkill:new("#sgs4v4_test_probe")
  probe.event = fk.Damaged
  probe.priority = 0
  probe.triggerable = function(self, event, target, player, data) return target == player end
  probe.trigger = function(self, event, target, player, data)
    table.insert(seen, { dead = player.dead, general = player.general })
  end
  Fk.skills[probe.name] = probe -- test-only registration
  room.logic:addTriggerSkill(probe)

  local old = L[1].general
  kill(room, L[1], R[1])
  check(#seen == 1 and seen[1].dead and seen[1].general == old,
    "new general does not see fk.Damaged of the killing blow (still dead then)")
  check(not L[1].dead, "swap done once the damage is over")

  -- direct killPlayer (no damage event): immediate swap
  H.run(room, function() room:killPlayer{ who = R[1] } end)
  check(not R[1].dead and #rec.swaps == 2, "direct death swaps immediately")

  -- death in own turn: lose all hp at the start of the play phase
  local victim = L[2]
  local turn_probe = TriggerSkill:new("#sgs4v4_test_turn")
  turn_probe.event = fk.EventPhaseStart
  turn_probe.priority = 0
  turn_probe.triggerable = function(self, event, target, player, data)
    return target == player and player == victim and player.phase == Player.Play
  end
  turn_probe.trigger = function(self, event, target, player, data)
    room:loseHp(player, player.hp, "test")
  end
  Fk.skills[turn_probe.name] = turn_probe
  room.logic:addTriggerSkill(turn_probe)
  local nreq = #rec.requests
  H.run(room, function()
    room:setCurrent(victim)
    GameEvent.Turn:create(TurnData:new(victim, "game_rule")):exec()
  end)
  local s = rec.swaps[#rec.swaps]
  check(s and s.player == victim and s.in_own_turn, "victim swapped during own turn")
  check(not victim.dead and victim.phase == Player.NotActive, "turn is over")
  check(hand(victim) == 4, "no further phases for the new general this turn (hand %d)", hand(victim))
  local played = false
  for i = nreq + 1, #rec.requests do
    if rec.requests[i].command == "PlayCard" then played = true end
  end
  check(not played, "no PlayCard request after dying in own turn")
  check(#H.logsOfType(rec, "$TurnEnd") == 1, "turn ended normally")
  H.close(room)
end

------------------------------------------------------------------------
printf("--- scenario 4: explicit picks, invalid replies")
do
  local chosen = {}
  local room, rec = H.newRoom{ scripted = true, seed = 44, reply_fn = function(id, command, data)
    if command == "AskForGeneral" then
      if data[5] == "sgs4v4_lord_choose" then
        return { data[7].lord_pool[1], data[7].lord_pool[2] } -- illegal: 2 lord generals
      elseif id == 1 then
        chosen.offer = data[1]
        return { data[1][#data[1]], data[1][#data[1] - 1] }
      elseif id == 2 then
        return { "no_such_general", data[1][1] } -- illegal
      elseif id == 3 then
        return { data[1][1], data[1][1] } -- illegal: duplicate
      end
    elseif command == "AskForChoices" and id == 1 then
      chosen.choices = data[1]
      return { data[1][2] } -- second pick goes in play
    end
  end }
  local st = C.getState(room)
  local lord = room:getLord()
  local p1 = room:getPlayerById(1)
  if p1 ~= lord then
    check(p1.general == chosen.offer[#chosen.offer - 1] and st.backup[1] == chosen.offer[#chosen.offer],
      "player 1 got exactly what he picked (in play %s, backup %s)", p1.general, tostring(st.backup[1]))
  end
  local lord_req = rec.requests[1].data[lord.id]
  check(U.isValidPick({ lord.general, st.backup[lord.id] }, lord_req[1], lord_req[7].lord_pool),
    "illegal lord reply (2 lord generals) replaced by a legal pick: %s + %s", lord.general, st.backup[lord.id])
  local seen = {}
  for _, p in ipairs(room.players) do
    check(Fk.generals[p.general] and Fk.generals[st.backup[p.id]] and p.general ~= st.backup[p.id], "valid pair for player %d", p.id)
    check(not seen[p.general] and not seen[st.backup[p.id]], "no duplicates")
    seen[p.general], seen[st.backup[p.id]] = true, true
  end
  H.close(room)
end

------------------------------------------------------------------------
printf("--- scenario 5: kill reward by side (behind 2+X, even 2, ahead max(2-X,0))")
do
  check(U.killRewardDrawNum(4, 4) == 2 and U.killRewardDrawNum(1, 1) == 2, "unit: even -> 2")
  check(U.killRewardDrawNum(3, 4) == 3 and U.killRewardDrawNum(2, 4) == 4 and U.killRewardDrawNum(1, 4) == 5,
    "unit: behind -> 2+X")
  check(U.killRewardDrawNum(4, 3) == 1 and U.killRewardDrawNum(4, 2) == 0 and U.killRewardDrawNum(4, 1) == 0,
    "unit: ahead -> max(2-X, 0)")
  local room, rec = H.newRoom{ scripted = true, seed = 55 }
  local st = C.getState(room)
  local L, R = H.byRole(room, "loyalist"), H.byRole(room, "rebel")
  -- take the backups away so that every death is final
  for _, p in ipairs(room.players) do st.backup[p.id] = nil end
  -- R1 kills L1: after the death 3 (A) v 4 (B); killer's side B ahead by 1 -> 1
  local gain = kill(room, L[1], R[1])
  check(L[1].dead and gain == 1, "ahead by 1 -> 1 (got %d)", gain)
  -- L2 kills R1: after the death 3 v 3 -> even -> 2
  gain = kill(room, R[1], L[2])
  check(gain == 2, "even after the death -> 2 (got %d)", gain)
  -- R2 kills L2: 2 v 3, B ahead by 1 -> 1
  gain = kill(room, L[2], R[2])
  check(gain == 1, "ahead by 1 -> 1 (got %d)", gain)
  -- R2 kills L3: 1 v 3, B ahead by 2 -> 0
  gain = kill(room, L[3], R[2])
  check(gain == 0, "ahead by 2 -> 0 (got %d)", gain)
  -- the lord (team A, 1 left) kills R2: 1 v 2, A behind by 1 -> 3
  local lord = room:getLord()
  gain = kill(room, R[2], lord)
  check(gain == 3, "behind by 1 -> 2+1 = 3 (got %d)", gain)
  check(not room.game_finished, "game goes on")
  H.close(room)
end

------------------------------------------------------------------------
printf("--- scenario 6: a leader who kills a teammate discards all his cards")
do
  local room, rec = H.newRoom{ scripted = true, seed = 66 }
  local lord = room:getLord()
  local renegade = H.byRole(room, "renegade")[1]
  local L, R = H.byRole(room, "loyalist"), H.byRole(room, "rebel")
  -- give both leaders an equip too
  H.run(room, function()
    for _, p in ipairs{ lord, renegade } do
      local equip = table.find(room.draw_pile, function(id) return Fk:getCardById(id).type == Card.TypeEquip end)
      room:moveCardIntoEquip(p, equip, "test", true)
    end
  end)
  check(#lord:getCardIds("he") > 1 and #renegade:getCardIds("he") > 1, "leaders hold hand + equip cards")
  local gain = kill(room, L[1], lord)
  check(not L[1].dead, "the loyalist swaps")
  check(#lord:getCardIds("he") == 0, "lord killed a loyalist -> discards all (%d left)", #lord:getCardIds("he"))
  kill(room, R[1], renegade)
  check(#renegade:getCardIds("he") == 0, "renegade killed a rebel -> discards all (%d left)", #renegade:getCardIds("he"))
  check(#H.logsOfType(rec, "#Sgs4v4KillTeammate") == 2, "two penalty logs")
  -- a non-leader killing a teammate: nothing
  local before = #L[2]:getCardIds("he")
  kill(room, L[3], L[2])
  check(#L[2]:getCardIds("he") == before, "loyalist killing a loyalist: no penalty")
  -- a leader killing an enemy: reward, no penalty
  before = #lord:getCardIds("he")
  gain = kill(room, R[2], lord)
  check(gain >= 1 and #lord:getCardIds("he") == before + gain, "lord killing a rebel: reward only (%d)", gain)
  H.close(room)
end

------------------------------------------------------------------------
printf("--- scenario 7: surrender (leaders only, the team loses)")
do
  local mode = Fk.game_modes["sgs4v4_mode"]
  local room, rec = H.newRoom{ scripted = true, seed = 77 }
  local lord = room:getLord()
  local renegade = H.byRole(room, "renegade")[1]
  local L, R = H.byRole(room, "loyalist"), H.byRole(room, "rebel")
  for _, p in ipairs{ L[1], R[1] } do
    local r = mode:surrenderFunc(10, p)
    check(#r == 1 and not r[1].passed, "%s may not surrender", p.role)
  end
  for _, p in ipairs{ lord, renegade } do
    local r = mode:surrenderFunc(10, p)
    check(#r >= 1 and table.every(r, function(c) return c.passed end), "%s may surrender at once", p.role)
  end
  -- the client asks the same function (CheckSurrenderAvailable uses Self)
  local cr = CheckSurrenderAvailable()
  local self_leader = C.isLeader(room:getPlayerById(Self.id))
  check(cr[1].passed == self_leader, "client surrender check matches (leader %s)", tostring(self_leader))
  -- a non-leader's surrender request is refused by the server
  room:handleSurrender(R[1].id)
  check(not R[1].surrendered and not room.hasSurrendered, "server refuses a rebel's surrender")
  -- the renegade surrenders -> team A wins
  room:handleSurrender(renegade.id)
  check(room.hasSurrendered, "server accepts the renegade's surrender")
  H.run(room, function()
    local req = Request:new({ lord }, "AskForSkillInvoke")
    req:setData(lord, { "test", "" })
    req:ask() -- any request: the surrender check runs when it finishes
  end)
  check(room.game_finished and rec.winners == "lord+loyalist", "renegade surrendered -> team A wins (%s)",
    tostring(rec.winners))
  H.close(room)
  -- the lord surrenders -> team B wins
  room, rec = H.newRoom{ scripted = true, seed = 78 }
  lord = room:getLord()
  room:handleSurrender(lord.id)
  H.run(room, function()
    local req = Request:new({ lord }, "AskForSkillInvoke")
    req:setData(lord, { "test", "" })
    req:ask()
  end)
  check(room.game_finished and rec.winners == "renegade+rebel", "lord surrendered -> team B wins (%s)",
    tostring(rec.winners))
  H.close(room)
end

------------------------------------------------------------------------
printf("--- scenario 8: the renegade leader picks with lord generals and owns lord skills")
do
  local leader_pool = {}
  local room, rec = H.newRoom{ scripted = true, seed = 88, reply_fn = function(id, command, data)
    if command == "AskForGeneral" and data[5] == "sgs4v4_lord_choose" then
      local pool = data[7].lord_pool
      if #pool > 0 then
        leader_pool[id] = pool[1]
        local other = table.find(data[1], function(g) return not table.contains(pool, g) end)
        return { pool[1], other }
      end
    elseif command == "AskForChoices" and leader_pool[id] and table.contains(data[1], leader_pool[id]) then
      return { leader_pool[id] } -- the lord general goes in play
    end
  end }
  local st = C.getState(room)
  local renegade = H.byRole(room, "renegade")[1]
  local lord = room:getLord()
  local req = rec.requests[1]
  check(req.command == "AskForGeneral" and #req.players == 2, "leaders asked together")
  check(#req.data[renegade.id][7].lord_pool >= 1, "the renegade is offered lord generals")
  check(renegade.general == leader_pool[renegade.id], "the renegade plays the lord general %s", tostring(renegade.general))
  local function lordSkills(g)
    return table.filter(Fk.generals[g]:getSkillNameList(true), function(s) return Fk.skills[s]:hasTag(Skill.Lord) end)
  end
  for _, who in ipairs{ lord, renegade } do
    local ls = lordSkills(who.general)
    check(#ls > 0, "%s's general %s has lord skills", who.role, who.general)
    for _, s in ipairs(ls) do
      check(who:hasSkill(s, true, true), "%s owns lord skill %s at game start", who.role, s)
    end
  end
  -- a non-leader never gets lord skills: hand the lord's general to a rebel by changeHero
  local rebel = H.byRole(room, "rebel")[1]
  H.run(room, function() room:changeHero(rebel, lord.general, false, false, false, false, false) end)
  for _, s in ipairs(lordSkills(lord.general)) do
    check(not rebel:hasSkill(s, true, true), "a rebel does not get lord skill %s", s)
  end
  -- backup with lord skills comes on for the renegade: lord skills granted on the swap too
  local spare = table.find(Fk.lords, function(g)
    return Fk.generals[g] and g ~= renegade.general and g ~= lord.general and #lordSkills(g) > 0
      and #table.filter(lordSkills(g), function(s) return #(Fk.skills[s]:getSkeleton().attached_kingdom or {}) > 0 end) == 0
  end)
  check(spare ~= nil, "found a spare lord general (%s)", tostring(spare))
  st.backup[renegade.id] = spare
  kill(room, renegade, H.byRole(room, "loyalist")[1])
  check(not renegade.dead and renegade.general == spare, "renegade's backup %s came on", spare)
  for _, s in ipairs(lordSkills(spare)) do
    check(renegade:hasSkill(s, true, true), "renegade owns lord skill %s after the swap", s)
  end
  for _, s in ipairs(lordSkills(leader_pool[renegade.id])) do
    if not table.contains(lordSkills(spare), s) then
      check(not renegade:hasSkill(s, true, true), "old lord skill %s removed", s)
    end
  end
  H.close(room)
end

return H.finish("test_rules")
