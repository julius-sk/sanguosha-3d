-- General: 族钟会 (tj026__zuzhonghui) / Skill: 迂志 (tj026__yuzhi)
-- adapted from ol/pkg/menfa/skills/yuzhi.lua (FreeKill community package, GPL-3.0); penalty rewritten
local yuzhi = fk.CreateSkill{
  name = "tj026__yuzhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj026__yuzhi"] = "迂志",
  [":tj026__yuzhi"] = "锁定技，每轮开始时，你展示一张手牌并摸X张牌（X为此牌牌名字数）；每轮结束时，你弃置以此法展示的牌，若你本轮使用牌的数量或上一轮因此技能摸的牌数小于X，你选择一项：1.受到1点雷电伤害并选择一名角色直到其回合结束时非锁定失效；2.失去“保族”并与一名其他角色交换座次。",

  ["#tj026__yuzhi-card"] = "迂志：展示一张手牌，摸其牌名字数的牌",
  ["@@tj026__yuzhi-inhand-round"] = "迂志",
  ["@tj026__yuzhi-round"] = "迂志",
  ["tj026__yuzhi1"] = "受到1点雷电伤害，令一名角色非锁定技失效直到其回合结束",
  ["tj026__yuzhi2"] = "失去“保族”，与一名其他角色交换座次",
  ["#tj026__yuzhi-invalid"] = "迂志：选择一名角色，其非锁定技失效直到其回合结束",
  ["#tj026__yuzhi-swap"] = "迂志：选择一名其他角色，与其交换座次",
  ["@@tj026__yuzhi_invalid"] = "迂志 失效",
}

yuzhi:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(yuzhi.name) and not player:isKongcheng()
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = yuzhi.name,
      prompt = "#tj026__yuzhi-card",
      cancelable = false,
    })
    if #cards == 0 then
      cards = { table.random(player:getCardIds("h")) }
    end
    local n = Fk:getCardById(cards[1]):getNameLength()
    room:setCardMark(Fk:getCardById(cards[1]), "@@tj026__yuzhi-inhand-round", 1)
    player:showCards(cards)
    if player.dead then return false end
    room:setPlayerMark(player, "@tj026__yuzhi-round", n)
    -- fix 2026-12-14：“上一轮摸的牌数”在这里按轮次记录（原来靠 RoundEnd 的 on_refresh 顺序）
    local round = room:getBanner("RoundCount") or 0
    local hist = player:getTableMark("tj026__yuzhi_hist") -- {轮次, 摸牌数}
    room:setPlayerMark(player, "tj026__yuzhi_last-round", hist[1] == round - 1 and hist[2] or 0)
    room:setPlayerMark(player, "tj026__yuzhi_hist", { round, n })
    player:drawCards(n, yuzhi.name)
  end,
})

yuzhi:addEffect(fk.RoundEnd, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(yuzhi.name) and player:usedSkillTimes(yuzhi.name, Player.HistoryRound) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@tj026__yuzhi-inhand-round") > 0
    end)
    if #cards > 0 then
      for _, id in ipairs(cards) do
        room:setCardMark(Fk:getCardById(id), "@@tj026__yuzhi-inhand-round", 0)
      end
      room:throwCard(cards, yuzhi.name, player, player)
      if player.dead then return end
    end
    local x = player:getMark("@tj026__yuzhi-round")
    if x == 0 then return false end
    -- the "last round" comparison is skipped in the first round (nothing was drawn before it)
    if room:getBanner("RoundCount") == 1 or player:getMark("tj026__yuzhi_last-round") >= x then
      local use_events = room.logic:getEventsOfScope(GameEvent.UseCard, x, function(e)
        return e.data.from == player
      end, Player.HistoryRound)
      if #use_events >= x then return end
    end
    local choices = { "tj026__yuzhi1" }
    if player:hasSkill("tj026__baozu", true) and #room:getOtherPlayers(player, false) > 0 then
      table.insert(choices, "tj026__yuzhi2")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "tj026__yuzhi1", "tj026__yuzhi2" },
      skill_name = yuzhi.name,
    })
    if choice == "tj026__yuzhi2" and table.contains(choices, choice) then
      room:handleAddLoseSkills(player, "-tj026__baozu")
      if player.dead then return end
      local others = room:getOtherPlayers(player, false)
      if #others == 0 then return end
      local to = room:askToChoosePlayers(player, {
        targets = others,
        min_num = 1,
        max_num = 1,
        prompt = "#tj026__yuzhi-swap",
        skill_name = yuzhi.name,
        cancelable = false,
      })[1] or others[1]
      room:swapSeat(player, to)
      room.alive_players = table.filter(room.players, function(p) return not p.dead end) -- 引擎换座后不重排存活列表，这里按座次重排
    else
      room:damage{
        to = player,
        damage = 1,
        damageType = fk.ThunderDamage,
        skillName = yuzhi.name,
      }
      if player.dead then return end
      local to = room:askToChoosePlayers(player, {
        targets = room.alive_players,
        min_num = 1,
        max_num = 1,
        prompt = "#tj026__yuzhi-invalid",
        skill_name = yuzhi.name,
        cancelable = false,
      })[1] or player
      room:addPlayerMark(to, MarkEnum.UncompulsoryInvalidity, 1)
      room:addPlayerMark(to, "@@tj026__yuzhi_invalid", 1)
    end
  end,
})

-- the invalidity lasts until the end of that player's turn
yuzhi:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@@tj026__yuzhi_invalid") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, MarkEnum.UncompulsoryInvalidity, player:getMark("@@tj026__yuzhi_invalid"))
    room:setPlayerMark(player, "@@tj026__yuzhi_invalid", 0)
  end,
})

-- AI (locked skill, internal choices):
-- show a card whose name length X is <= last round's X (avoids the penalty), at most 3, cheapest first;
-- penalty: take the damage while healthy (and silence an enemy), otherwise give up 保族.
yuzhi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= yuzhi.name then return nil end
    local last = ai.player:getMark("tj026__yuzhi_tmp")
    local cap = (last > 0 and ai.room:getBanner("RoundCount") ~= 1) and math.min(3, last) or 3
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local best, best_n = nil, 0
    for _, id in ipairs(cards) do
      local n = Fk:getCardById(id):getNameLength()
      if n <= cap and n > best_n then best, best_n = id, n end
    end
    return { best or cards[1] }, 1
  end,
})
yuzhi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if ai.player.hp <= 2 and table.contains(choices, "tj026__yuzhi2") then return { "tj026__yuzhi2" }, 1 end
    return { "tj026__yuzhi1" }, 1
  end,
})
yuzhi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local want_enemy = (ai.data[2] or ""):startsWith("#tj026__yuzhi-invalid")
    for _, p in ipairs(targets) do
      if p ~= ai.player and (want_enemy and ai:isEnemy(p) or (not want_enemy and ai:isFriend(p))) then return { p }, 1 end
    end
    for _, p in ipairs(targets) do
      if p ~= ai.player then return { p }, 1 end
    end
    return { targets[1] }, 1
  end,
})

return yuzhi
