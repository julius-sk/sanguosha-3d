-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- sgs4v4_mode: "4v4 身份战" (4v4 identity battle).
-- Game flow overrides (role deal, seat 1, two-general pick) + the GameMode
-- object (teams, kill reward, win check). Death / swap handling is in
-- core.lua and skills/sgs4v4_rule.lua.

local U = require "packages.sgs4v4.rule_util"
local C = require "packages.sgs4v4.core"

local MODE_NAME = "sgs4v4_mode"
local RULE_LORD = "sgs4v4_lord_choose"
local RULE_NORMAL = "sgs4v4_general_choose"

------------------------------------------------------------------------
-- Choose-general rules (run on the client for the box, on the server for
-- the timeout default).
------------------------------------------------------------------------

local function ruleRand(n)
  if RoomInstance then return RoomInstance:random(n) end
  return math.random(n)
end

Fk:addChooseGeneralRule{
  name = RULE_LORD,
  card_filter = function(to_select, selected, data, extra_data)
    return U.canPickMore(to_select, selected, extra_data.lord_pool or {})
  end,
  feasible = function(selected, data, extra_data)
    return U.isValidPick(selected, data, extra_data.lord_pool or {})
  end,
  prompt = "#sgs4v4-choose-lord",
  default_choice = function(data, extra_data)
    return U.randomPick(data, extra_data.lord_pool or {}, ruleRand)
  end,
}

Fk:addChooseGeneralRule{
  name = RULE_NORMAL,
  card_filter = function(to_select, selected, data, extra_data)
    return U.canPickMore(to_select, selected, nil)
  end,
  feasible = function(selected, data, extra_data)
    return U.isValidPick(selected, data, nil)
  end,
  prompt = "#sgs4v4-choose-generals",
  default_choice = function(data, extra_data)
    return U.randomPick(data, nil, ruleRand)
  end,
}

--- "@[sgs4v4_general]..." marks: the value is a general name; the mark shows the name and a
--- click opens the general card (skills readable). Used for the backup general, which is only
--- ever sent to its owner (see core.notifyBackup).
Fk:addQmlMark{
  name = "sgs4v4_general",
  how_to_show = function(name, value, p)
    if type(value) ~= "string" then return " " end
    return Fk:translate(value)
  end,
  qml = function(name, value, p)
    return {
      uri = "LunarLtk.Pages.InfoPopups",
      name = "ViewGeneralPile",
      prop = { cardNames = { value } },
    }
  end,
}

------------------------------------------------------------------------
-- Game logic
------------------------------------------------------------------------

local function getLogic()
  ---@class Sgs4v4Logic: GameLogic
  local logic = GameLogic:subclass("sgs4v4_logic")

  --- Rule 1 + 2a + 3: deal 1 lord, 3 loyalists, 1 renegade, 3 rebels; redeal
  --- while one team would sit in 4 consecutive seats; both leaders (lord and
  --- renegade) are public (用户裁定 2026-12-14: 内奸是反内方主帅，开局亮身份).
  function logic:assignRoles()
    local room = self.room
    local roles = U.dealRoles(function(n) return room:random(n) end)
    for i, p in ipairs(room.players) do
      p.role = roles[i]
      if p.role == "lord" or p.role == "renegade" then
        room:setPlayerProperty(p, "role_shown", true)
      end
      room:broadcastProperty(p, "role")
    end
  end

  --- Rule 2b: "随机一号位" - seat 1 is uniformly random among all 8 players
  --- (not necessarily the lord). A rotation keeps all neighbours intact.
  function logic:adjustSeats()
    local room = self.room
    local first = room:random(#room.players)
    room:arrangeSeats(U.rotate(room.players, first))
  end

  --- Split a pick into (general in play, backup) given the chosen general in play.
  ---@return string main, string backup
  local function splitMainBackup(pair, main)
    if main == pair[2] then return pair[2], pair[1] end
    return pair[1], pair[2]
  end

  --- Ask `players` at the same time to pick 2 of their own candidates.
  --- offers[id] = candidates, pools[id] = lord-general group (leaders only) or nil.
  ---@return table<integer, string[]> picks
  local function askPicks(room, players, offers, pools, rule)
    local rand = function(n) return room:random(n) end
    local n = U.config.pick_num
    local req = Request:new(players, "AskForGeneral")
    req.timeout = room:getSettings("generalTimeout") or room.timeout
    req.focus_text = "AskForGeneral"
    for _, p in ipairs(players) do
      local pool = pools[p.id]
      -- { generals, n, no_convert, heg, rule, prompt, extra_data }
      req:setData(p, { offers[p.id], n, true, false, rule, "", { n = n, lord_pool = pool } })
      req:setDefaultReply(p, U.randomPick(offers[p.id], pool, rand))
    end
    req:ask()
    local picks = {}
    for _, p in ipairs(players) do
      local result = req:getResult(p)
      if not U.isValidPick(result, offers[p.id], pools[p.id]) then
        result = U.randomPick(offers[p.id], pools[p.id], rand)
      end
      picks[p.id] = result
    end
    return picks
  end

  --- Everybody in `players` decides (simultaneously) which pick goes in play; generals
  --- are set (public or private), the backup is stored, unused candidates go back.
  local function settle(room, players, offers, picks, public)
    local st = C.getState(room)
    local mains = room:askToJointChoice(players[1], {
      players = players,
      choices = table.map(players, function(p) return { picks[p.id][1], picks[p.id][2] } end),
      skill_name = "sgs4v4_choose_main",
      prompt = "#sgs4v4-choose-main",
    })
    local unused = {}
    for _, p in ipairs(players) do
      local p_main, p_backup = splitMainBackup(picks[p.id], mains[p])
      room:prepareGeneral(p, p_main, "", public)
      st.backup[p.id] = p_backup
      for _, g in ipairs(offers[p.id]) do
        if g ~= p_main and g ~= p_backup then table.insert(unused, g) end
      end
    end
    room:returnToGeneralPile(unused, "random")
  end

  --- Rule 4: everybody ends with two generals (in play + secret backup).
  --- 用户裁定 2026-12-14（第 2 轮实战）：两方主帅（主公、内奸）先同时选将，候选都含主公将；
  --- 两人的登场武将公示后，其余 6 人再同时选。
  function logic:chooseGenerals()
    local room = self.room ---@type Room
    local cfg = U.config
    local lord = room:getLord()
    local renegade = table.find(room.players, function(p) return p.role == "renegade" end)
    if not lord or not renegade or #room.players ~= cfg.player_num then
      fk.qWarning(string.format("[sgs4v4] needs exactly %d players with one lord, got %d players",
        cfg.player_num, #room.players))
      room:sendLog{ type = "#Sgs4v4NeedEight", toast = true }
      room:gameOver("")
      return
    end
    room:setCurrent(room.players[1])

    local need = #room.players * cfg.pick_num
    if #room.general_pile < need then
      room:sendLog{
        type = "#NoEnoughGeneralDraw",
        arg = #room.general_pile,
        arg2 = need,
        toast = true,
      }
      room:gameOver("")
      return
    end

    -- ---- the two leaders pick first, at the same time --------------
    local leaders = { lord, renegade }
    local lords_left = #table.filter(room.general_pile, function(g) return table.contains(Fk.lords, g) end)
    local pool_num = U.leaderPoolNum(lords_left)
    local offers, pools = {}, {}
    for _, p in ipairs(leaders) do -- both lord-general groups first (the normal draw may hold lord generals)
      pools[p.id] = room:findGenerals(function(g) return table.contains(Fk.lords, g) end, pool_num)
    end
    for _, p in ipairs(leaders) do
      local normal_num = math.min(cfg.lord_normal_num, #room.general_pile)
      offers[p.id] = table.connect(pools[p.id], room:getNGenerals(normal_num))
    end
    local picks = askPicks(room, leaders, offers, pools, RULE_LORD)
    -- the leaders' generals in play are public before the others pick
    settle(room, leaders, offers, picks, true)
    room:askToChooseKingdom(leaders)
    for _, p in ipairs(leaders) do
      room:broadcastProperty(p, "kingdom")
      C.notifyBackup(room, p)
      for _, sname in ipairs(Fk.generals[p.general]:getSkillNameList(true)) do
        room:doBroadcastNotify("AddSkill", { p.id, sname })
      end
      room:sendLog{ type = "#Sgs4v4LeaderGeneral", from = p.id, arg = p.general, arg2 = p.role, toast = true }
    end

    -- ---- everybody else picks simultaneously ----------------------
    local others = table.filter(room:getOtherPlayers(lord, true, true), function(p) return p ~= renegade end)
    local per = U.candidateNumFor(#room.general_pile, #others)
    if not per then
      room:sendLog{
        type = "#NoEnoughGeneralDraw",
        arg = #room.general_pile,
        arg2 = #others * cfg.pick_num,
        toast = true,
      }
      room:gameOver("")
      return
    end
    if per < cfg.normal_candidate_num then
      room:sendLog{
        type = "#Sgs4v4FewGenerals",
        arg = per,
        arg2 = cfg.normal_candidate_num,
        toast = true,
      }
    end

    local dealt = room:getNGenerals(per * #others)
    offers = {}
    for i, p in ipairs(others) do
      offers[p.id] = table.slice(dealt, (i - 1) * per + 1, i * per + 1)
    end
    picks = askPicks(room, others, offers, {}, RULE_NORMAL)
    settle(room, others, offers, picks, false)
    room:askToChooseKingdom(others)
    for _, p in ipairs(others) do
      C.notifyBackup(room, p)
    end
  end

  --- The engine gives lord skills (主公技) only to role "lord". In this mode the renegade is the
  --- other team's leader (public from the start), so he gets the lord skills of his general too.
  function logic:attachSkillToPlayer(player, skillName, exclusived)
    local skill = Fk.skills[skillName]
    if skill and skill:hasTag(Skill.Lord) and C.ownsLordSkills(player) then
      if exclusived and table.contains(exclusived, skillName) then return end
      if skill:hasTag(Skill.AttachedKingdom)
        and not table.contains(skill:getSkeleton().attached_kingdom, player.kingdom) then
        return
      end
      self.room:handleAddLoseSkills(player, skillName, nil, false, true)
      self:trigger(fk.EventAcquireSkill, player, { skill = skill, who = player })
      return
    end
    return GameLogic.attachSkillToPlayer(self, player, skillName, exclusived)
  end

  --- The group's own 174-card deck (defined by the tujian package from the website's deck list).
  --- Every card is printed for this room with the suit / number of the list; the engine's default
  --- pile goes to the void (still reachable by skills that fetch cards "from outside the game").
  --- Falls back to the default pile if the tujian package or one of its card names is missing.
  function logic:prepareDrawPile()
    local room = self.room
    local ok, deck = pcall(require, "packages.tujian.pkg.cards.deck")
    if ok and type(deck) == "table" then
      for _, spec in ipairs(deck) do
        if not Fk.all_card_types[spec[1]] then
          fk.qWarning("sgs4v4: deck card " .. spec[1] .. " is not installed, using the default pile")
          ok = false
          break
        end
      end
    end
    if not ok or type(deck) ~= "table" or #deck == 0 then
      return GameLogic.prepareDrawPile(self)
    end
    room:prepareDrawPile()
    for _, id in ipairs(room.draw_pile) do
      table.insert(room.void, id)
      room:setCardArea(id, Card.Void, nil)
    end
    local pile = {}
    for _, spec in ipairs(deck) do
      local card = room:printCard(spec[1], spec[2], spec[3])
      table.removeOne(room.void, card.id)
      room:setCardArea(card.id, Card.DrawPile, nil)
      table.insert(pile, card.id)
    end
    room.draw_pile = pile
    room:shuffleTable(pile)
    room:doBroadcastNotify("PrepareDrawPile", pile)
  end

  function logic:prepareForStart()
    GameLogic.prepareForStart(self)
    C.updateQuotaBanner(self.room)
  end

  return logic
end

------------------------------------------------------------------------
-- The mode
------------------------------------------------------------------------

local mode = fk.CreateGameMode{
  name = MODE_NAME,
  minPlayer = U.config.player_num,
  maxPlayer = U.config.player_num,
  -- a member of the role-mode family: lord skills work, nothing else changes
  main_mode = "role_mode",
  logic = getLogic,
  rule = "sgs4v4_rule",

  --- Both leaders get the standard lord bonus: +1 hp and +1 max hp (also for
  --- the backup general, since changeHero asks the mode for this too).
  get_adjusted = function(self, player)
    if (player.role == "lord" or player.role == "renegade") and player.role_shown then
      return { hp = player.hp + 1, maxHp = player.maxHp + 1 }
    end
    return {}
  end,

  --- Teams: lord + loyalists vs renegade + rebels.
  friend_enemy_judge = function(self, targetOne, targetTwo)
    if targetOne == targetTwo then return true end
    local a, b = U.teamOfRole(targetOne.role), U.teamOfRole(targetTwo.role)
    return a ~= nil and a == b
  end,

  --- Rule 7 ("首领出局即负"): the game ends as soon as a leader is out of
  --- the game for good. A leader whose backup is about to come on is not out.
  --- Surrender (用户裁定 2026-12-14): only a leader may surrender; his team loses at once.
  winner_getter = function(self, victim)
    local team = C.teamOf(victim)
    if victim.surrendered then
      if team and C.isLeader(victim) then
        return U.winnerStringOf(U.otherTeam(team))
      end
      return ""
    end
    local room = victim.room
    if C.isInGame(room, victim) then return "" end
    if team and victim.role == U.leaderRoleOf(team) then
      return U.winnerStringOf(U.otherTeam(team))
    end
    return ""
  end,

  --- Rule 6: killing a player of the other team draws cards (formula: rule_util.killRewardDrawNum,
  --- head counts after the death has been resolved).
  --- Killing a teammate: no reward; a leader (lord or renegade) who kills a teammate discards
  --- all his cards (用户裁定 2026-12-14: the standard "主公杀忠臣" penalty, for both leaders).
  reward_punish = function(self, victim, killer)
    if not killer or killer.dead or killer == victim then return end
    if C.isUnit(victim) then return end -- no reward / penalty for a summoned unit
    local room = victim.room
    local team = C.teamOf(killer)
    if team == C.teamOf(victim) then
      if C.isLeader(killer) and not killer:isNude() then
        room:sendLog{ type = "#Sgs4v4KillTeammate", from = killer.id, to = { victim.id }, toast = true }
        killer:throwAllCards("he")
      end
      return
    end
    local a, b = C.countInGame(room)
    local own, other = a, b
    if team == U.TEAM_B then own, other = b, a end
    local n = U.killRewardDrawNum(own, other)
    room:sendLog{
      type = "#Sgs4v4KillReward",
      from = killer.id,
      arg = own .. ":" .. other,
      arg2 = n,
    }
    if n > 0 then killer:drawCards(n, "kill") end
  end,

  --- Only a leader may surrender (his whole team loses); nobody else can.
  surrender_func = function(self, playedTime, player)
    if C.isLeader(player) then
      return { { text = "sgs4v4 leader surrender", passed = true } }
    end
    return { { text = "sgs4v4 only leader surrender", passed = false } }
  end,
}

return mode
