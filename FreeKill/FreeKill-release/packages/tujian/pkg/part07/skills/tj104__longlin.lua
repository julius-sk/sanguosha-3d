-- General: 界赵云 (tj104__jiezhaoyun) / Skill: 龙麟
-- original
local longlin = fk.CreateSkill {
  name = "tj104__longlin",
}

Fk:loadTranslationTable{
  ["tj104__longlin"] = "龙麟",
  [":tj104__longlin"] = "当你于回合外使用或打出手牌后，你可以展示牌堆顶的一张牌并将其交给一名角色。每个结束阶段开始时，若你发动过“龙胆”，你可将手牌补至体力上限并使用一张牌。",
  ["#tj104__longlin-show"] = "龙麟：你可以展示牌堆顶的一张牌并将其交给一名角色",
  ["#tj104__longlin-give"] = "龙麟：将%arg交给一名角色",
  ["#tj104__longlin-finish"] = "龙麟：你可以将手牌补至体力上限并使用一张牌",
  ["#tj104__longlin-use"] = "龙麟：你可以使用一张牌",
}

local spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(longlin.name) and player.room.current ~= player and
      data:isUsingHandcard(player)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = longlin.name,
      prompt = "#tj104__longlin-show",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = room:getNCards(1)
    if #ids == 0 then return end
    room:turnOverCardsFromDrawPile(player, ids, longlin.name)
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      skill_name = longlin.name,
      prompt = "#tj104__longlin-give:::" .. Fk:getCardById(ids[1]):toLogString(),
      cancelable = false,
    })
    local to = tos[1] or player
    if room:getCardArea(ids[1]) == Card.Processing then
      if to.dead then
        room:cleanProcessingArea(ids, longlin.name)
      else
        room:obtainCard(to, ids, true, fk.ReasonGive, player, longlin.name)
      end
    end
  end,
}

longlin:addEffect(fk.CardUseFinished, spec)
longlin:addEffect(fk.CardRespondFinished, spec)

longlin:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Finish and player:hasSkill(longlin.name) and
      player:usedSkillTimes("tj104__longdan", Player.HistoryTurn) > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = longlin.name,
      prompt = "#tj104__longlin-finish",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player.maxHp - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, longlin.name)
    end
    if player.dead then return end
    room:askToPlayCard(player, {
      skill_name = longlin.name,
      prompt = "#tj104__longlin-use",
      extra_data = { bypass_times = true, extraUse = true },
      cancelable = true,
    })
  end,
})

-- AI (batch3): always show & give the card to the friend (incl. self) with fewest hand cards; refill at the finish
-- phase when it draws at least one card.
longlin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if ai.data[2] == "#tj104__longlin-finish" then
      return ai.player.maxHp > ai.player:getHandcardNum()
    end
    return true
  end,
})
longlin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return { best or ai.player }, 1
  end,
})

return longlin
