-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- sgs4v4: server-side state and the death / backup-swap machinery.
--
-- Per-room state lives in room.logic.sgs4v4 (a plain Lua table, server only):
--   backup  [player id] -> general name still waiting on the bench
--   fallen  [player id] -> name of the general that died before the swap
--   quota   ["A"/"B"]   -> swaps the team may still perform
--   pending [player id] -> true between "death decided to swap" and the swap

local U = require "packages.sgs4v4.rule_util"

local M = {}

M.BANNER_A = "@sgs4v4_quota_a"
M.BANNER_B = "@sgs4v4_quota_b"
-- shown to the owner only; "@[sgs4v4_general]" = qml mark (mode.lua): click to read the general
M.MARK_BACKUP = "@[sgs4v4_general]sgs4v4_backup"
M.MARK_FALLEN = "@sgs4v4_fallen"   -- public, set after a swap

---@param room Room
function M.getState(room)
  local logic = room.logic
  if not logic.sgs4v4 then
    logic.sgs4v4 = {
      backup = {},
      fallen = {},
      pending = {},
      quota = {
        [U.TEAM_A] = U.config.swap_quota_per_team,
        [U.TEAM_B] = U.config.swap_quota_per_team,
      },
    }
  end
  return logic.sgs4v4
end

---@param player Player
---@return string?
function M.teamOf(player)
  return U.teamOfRole(player.role)
end

--- Leader of a team (lord or renegade).
---@param player Player
function M.isLeader(player)
  return player.role == "lord" or player.role == "renegade"
end

--- Players that get the lord skills (主公技) of their general. The engine already gives them to a
--- public lord; this mode adds the public renegade (the other team's leader).
---@param player Player
function M.ownsLordSkills(player)
  return M.isLeader(player) and player.role_shown == true
end

--- Give a renegade leader the lord skills of his current general that the engine left out
--- (changeHero only grants them to role "lord").
---@param room Room
---@param player ServerPlayer
function M.grantLordSkills(room, player)
  if player.role == "lord" or not M.ownsLordSkills(player) then return end
  local gen = Fk.generals[player.general]
  if not gen then return end
  local add = {}
  for _, sname in ipairs(gen:getSkillNameList(true)) do
    local skill = Fk.skills[sname]
    if skill and skill:hasTag(Skill.Lord) and not player:hasSkill(sname, true, true)
      and (not skill:hasTag(Skill.AttachedKingdom)
        or table.contains(skill:getSkeleton().attached_kingdom, player.kingdom)) then
      table.insert(add, sname)
    end
  end
  if #add > 0 then
    room:handleAddLoseSkills(player, table.concat(add, "|"), nil, false, true)
  end
end

--- A summoned unit (tujian package) is not a player of a team, alive or dead.
--- The mark "tj_summon_owner" is thrown away when the unit is buried (before
--- fk.Deathed and the kill reward), so look at the unit tag "tj_unit-noclear"
--- (kept through burial, visible to clients) and the server-side flag tj_is_unit.
--- 用户裁定 2026-12-14：出局的召唤单位可以再被召唤回来；只有真正的玩家出局后必须一直是死的。
---@param player Player
function M.isUnit(player)
  return player:getMark("tj_unit-noclear") ~= 0 or player.tj_is_unit == true
    or player:getMark("tj_summon_owner") ~= 0
end

--- "Still in the game": alive, or dead with a backup swap already decided.
---@param room Room
---@param player ServerPlayer
function M.isInGame(room, player)
  return (not player.dead) or M.getState(room).pending[player.id] == true
end

--- Players still in the game per team.
---@param room Room
---@return integer a, integer b
function M.countInGame(room)
  local a, b = 0, 0
  for _, p in ipairs(room.players) do
    -- summoned units (tujian package, mark "tj_summon_owner") are not players of a team
    if M.isInGame(room, p) and not M.isUnit(p) then
      local team = M.teamOf(p)
      if team == U.TEAM_A then a = a + 1 elseif team == U.TEAM_B then b = b + 1 end
    end
  end
  return a, b
end

--- Show the remaining swap quotas of both teams to everyone (top-left banner).
--- Values are strings so that "0" stays visible (a numeric 0 removes a mark).
---@param room Room
function M.updateQuotaBanner(room)
  local st = M.getState(room)
  room:setBanner(M.BANNER_A, tostring(st.quota[U.TEAM_A]))
  room:setBanner(M.BANNER_B, tostring(st.quota[U.TEAM_B]))
end

--- Tell only the owner which general sits on the bench.
---@param room Room
---@param player ServerPlayer
function M.notifyBackup(room, player)
  local g = M.getState(room).backup[player.id]
  player:doNotify("SetPlayerMark", { player.id, M.MARK_BACKUP, g or 0 })
end

--- Reveal a role to everyone (no-op if already public).
---@param room Room
---@param player ServerPlayer
function M.revealRole(room, player)
  if player.role_shown then return end
  room:setPlayerProperty(player, "role_shown", true)
  room:sendLog{
    type = "#Sgs4v4RevealRole",
    from = player.id,
    arg = player.role,
    toast = true,
  }
end

--- Called when a death is certain (before the engine's win check).
--- Reveals victim and killer, then decides whether the victim's backup comes
--- on; the quota is consumed here so that the win check and the kill reward
--- already see the final "who is still in the game" picture.
---@param room Room
---@param victim ServerPlayer
---@param killer? ServerPlayer
function M.onDeathDecide(room, victim, killer)
  local st = M.getState(room)
  M.revealRole(room, victim)
  if killer and killer ~= victim then
    M.revealRole(room, killer)
  end

  local team = M.teamOf(victim)
  if not team then return end
  if st.backup[victim.id] and st.quota[team] > 0 then
    st.quota[team] = st.quota[team] - 1
    st.pending[victim.id] = true
    M.updateQuotaBanner(room)
    room:sendLog{
      type = "#Sgs4v4QuotaUsed",
      from = victim.id,
      arg = "sgs4v4_team_" .. team,
      arg2 = st.quota[team],
      toast = true,
    }
  end
end

--- Called at the end of the death (after burial and reward).
--- Either announces that the player is out, or schedules the forced swap.
---
--- The swap is deferred to the end of the damage / hp-loss that killed the
--- general, so that the incoming general cannot react to (e.g. "after being
--- damaged" skills) the very damage that killed its predecessor.
---@param room Room
---@param victim ServerPlayer
function M.onDeathed(room, victim)
  local st = M.getState(room)
  if M.isUnit(victim) then return end -- a summoned unit, not a player
  if not st.pending[victim.id] then
    room:sendLog{
      type = st.backup[victim.id] and "#Sgs4v4OutNoQuota" or "#Sgs4v4Out",
      from = victim.id,
      toast = true,
    }
    -- 用户裁定 2026-12-14：没有名额（或没有备用）就直接出局，座位上只显示「已阵亡：某某」，
    -- 不再留着「备用：某某」让人以为还会换将。
    st.backup[victim.id] = nil
    st.fallen[victim.id] = victim.general
    M.notifyBackup(room, victim)
    room:setPlayerMark(victim, M.MARK_FALLEN, victim.general)
    return
  end

  local cur = room.logic:getCurrentEvent()
  local anchor = cur and (cur:findParent(GameEvent.Damage)
    or cur:findParent(GameEvent.LoseHp)
    or cur:findParent(GameEvent.ChangeHp))
  if anchor then
    anchor:addExitFunc(function()
      M.doSwap(room, victim)
    end)
  else
    M.doSwap(room, victim)
  end
end

--- Safety net: perform every swap that is still pending (used at turn end in
--- case the event the swap was attached to got shut down).
---@param room Room
function M.flushPendingSwaps(room)
  local st = M.getState(room)
  for _, p in ipairs(room.players) do
    if st.pending[p.id] then
      M.doSwap(room, p)
    end
  end
end

--- Run the fk.GameStart effects of `player`'s own general skills, for that player only
--- (the other players' game-start skills must not fire again).
---@param room Room
---@param player ServerPlayer
function M.debut(room, player)
  local skills = room.logic.skill_table[fk.GameStart] or {}
  local names = Fk.generals[player.general]:getSkillNameList(true)
  local event_obj = fk.GameStart:new(room, nil, nil)
  for _, skill in ipairs(table.simpleClone(skills)) do
    if player.dead or room.game_finished then break end
    if not skill.global and table.contains(names, skill:getSkeleton().name) then
      if skill:canRefresh(event_obj, nil, player, nil) then
        skill:refresh(event_obj, nil, player, nil)
      end
      if skill:triggerable(event_obj, nil, player, nil) then
        skill:trigger(event_obj, nil, player, nil)
      end
    end
  end
end

--- The forced swap itself. Idempotent.
---
--- What happens to the dead general's stuff (judgment call, see README):
---   * all hand / equip / judge cards, private piles and marks are already
---     gone: the standard burial (ServerPlayer:bury) ran during the death;
---   * every skill of the dead general (and any skill it had acquired) is
---     removed; skill use histories were reset by the burial;
---   * the new general comes on at full HP / its own max HP (the lord keeps
---     the standard +1), unchained, face up, and draws swap_draw_num cards;
---   * if the player died during his own turn, that turn ends.
---@param room Room
---@param player ServerPlayer
function M.doSwap(room, player)
  local st = M.getState(room)
  if not st.pending[player.id] then return end
  st.pending[player.id] = nil
  if room.game_finished or not player.dead then return end

  local old = player.general
  local new = st.backup[player.id]
  st.backup[player.id] = nil
  st.fallen[player.id] = old
  M.notifyBackup(room, player)

  room:sendLog{
    type = "#Sgs4v4Swap",
    from = player.id,
    arg = old,
    arg2 = new,
    toast = true,
  }

  -- 1. new general, new skills, new max hp (full)
  room:changeHero(player, new, true, false, false, true, true)
  M.grantLordSkills(room, player) -- the renegade leader keeps lord skills too

  -- drop whatever non-general skills the dead general had picked up
  local keep = Fk.generals[player.general]:getSkillNameList(true)
  local to_lose = {}
  for _, s in ipairs(player.player_skills) do
    if s.visible and not table.contains(keep, s.name)
      and not s.name:endsWith("&") and not s.name:startsWith("#") then
      table.insert(to_lose, "-" .. s.name)
    end
  end
  if #to_lose > 0 then
    room:handleAddLoseSkills(player, table.concat(to_lose, "|"), nil, false, true)
  end

  -- 2. back to life in the same seat
  room:revivePlayer(player, false, "sgs4v4_swap")
  -- Revive appends to alive_players; restore seat order.
  room.alive_players = table.filter(room.players, function(p) return not p.dead end)
  if player.hp ~= player.maxHp then
    room:setPlayerProperty(player, "hp", player.maxHp)
  end
  local shield = Fk.generals[player.general].shield or 0
  if player.shield ~= shield then
    room:setPlayerProperty(player, "shield", shield)
  end

  room:setPlayerMark(player, M.MARK_FALLEN, old)

  -- 3. fresh hand
  -- 用户裁定 2026-12-13：换将上场拿的牌是「分配手牌」（同开局发牌），不是摸牌，不触发「摸牌后」类技能。
  -- 不用 GameEvent.DrawInitial：它从牌堆随机抽，发完还会把整个牌堆重洗（用户裁定：发完将不洗牌堆）。
  -- 这里照开局发牌的方式直接把牌放进手牌（不产生摸牌移动），但从牌堆顶按顺序发，牌堆其余顺序不变；
  -- 仍触发「分配起始手牌」前后的时机，改起始手牌数的技能照样生效。
  if U.config.swap_draw_num > 0 then
    local draw_data = DrawInitialData:new{ num = U.config.swap_draw_num }
    room.logic:trigger(fk.DrawInitialCards, player, draw_data)
    local ids = {}
    if draw_data.num > 0 then
      ids = room:getNCards(draw_data.num) -- 牌堆不够时会先把弃牌堆洗进来，和摸牌一样
    end
    if #ids > 0 then
      player:addCards(Player.Hand, ids)
      for _, id in ipairs(ids) do Fk:filterCard(id, player) end
      local move = { moveInfo = {}, to = player, toArea = Card.PlayerHand, moveReason = fk.ReasonDraw }
      for _, id in ipairs(ids) do
        table.insert(move.moveInfo, { cardId = id, fromArea = Card.DrawPile })
      end
      room:notifyMoveCards(nil, { move }) -- 只通知界面，不是移动事件，不触发「获得牌/摸牌后」
      for _, id in ipairs(ids) do
        table.removeOne(room.draw_pile, id)
        room:setCardArea(id, Card.PlayerHand, player.id)
      end
      room:syncDrawPile()
    end
    player._sgs4v4_swap_dealt = #ids -- 测试用：实际分配的张数（顾音等会改起始手牌数）
    draw_data.cards = ids
    room.logic:trigger(fk.AfterDrawInitialCards, player, draw_data)
  end

  -- 3b. "游戏开始时" skills of the incoming general fire now (user ruling 2026-12-11:
  --     「游戏开始时」包含「你登场时」)
  M.debut(room, player)

  -- 4. dying in your own turn ends that turn
  if room.current == player and player.phase ~= Player.NotActive then
    room:endTurn()
  end
end

return M
