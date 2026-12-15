-- General: tj008__mouzhenji (谋甄姬)  Skill: tj008__qingguo (倾国)
-- original
local skill = fk.CreateSkill {
  name = "tj008__qingguo",
}

Fk:loadTranslationTable{
  ["tj008__qingguo"] = "倾国",
  [":tj008__qingguo"] = "出牌阶段限两次，你可以将一张红色手牌交给一名其他角色，然后令其交给你一张黑色牌，若无法执行则其明置所有手牌。当你成为其他角色【杀】或普通锦囊的目标时，你可以弃置一张黑牌，令此牌对你无效。",

  ["#tj008__qingguo"] = "倾国：将一张红色手牌交给一名其他角色，然后其须交给你一张黑色牌，否则其展示所有手牌",
  ["#tj008__qingguo-give"] = "倾国：请交给 %src 一张黑色牌",
  ["#tj008__qingguo-discard"] = "倾国：你可以弃置一张黑色牌，令 %dest 使用的%arg对你无效",
}

skill:addEffect("active", {
  anim_type = "control",
  prompt = "#tj008__qingguo",
  card_num = 1,
  target_num = 1,
  times = function(self, player)
    return player.phase == Player.Play and 2 - player:usedEffectTimes(skill.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedEffectTimes(skill.name, Player.HistoryPhase) < 2
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and
      Fk:getCardById(to_select).color == Card.Red
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    room:moveCardTo(effect.cards, Card.PlayerHand, to, fk.ReasonGive, skill.name, nil, true, player)
    if player.dead or to.dead then return end
    local blacks = table.filter(to:getCardIds("he"), function(id)
      return Fk:getCardById(id).color == Card.Black
    end)
    if #blacks > 0 then
      local cards = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        pattern = tostring(Exppattern{ id = blacks }),
        skill_name = skill.name,
        prompt = "#tj008__qingguo-give:" .. player.id,
        cancelable = false,
      })
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, skill.name, nil, true, to)
        return
      end
    end
    -- 明置所有手牌：持续对所有角色可见，直到离开手牌区（明置机制见 pkg/cards/skills/tj_shown.lua）
    for _, id in ipairs(to:getCardIds("h")) do
      room:setCardMark(Fk:getCardById(id), "@@tj_shown-inhand", 1)
    end
  end,
})

skill:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and data.from ~= player and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      pattern = ".|.|spade,club",
      skill_name = skill.name,
      prompt = "#tj008__qingguo-discard::" .. data.from.id .. ":" .. data.card:toLogString(),
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:throwCard(event:getCostData(self).cards, skill.name, player, player)
    data:setNullified()
  end,
})

-- AI
local function blackCount(p)
  return #table.filter(p:getCardIds("he"), function(id) return Fk:getCardById(id).color == Card.Black end)
end
-- play phase: hand away my remaining red hand cards (no peach) when the uses left can empty them, which
-- triggers 洛神; a friend holding a black card is the best partner, then an enemy holding one.
skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local reds = table.filter(player:getCardIds("h"), function(id) return Fk:getCardById(id).color == Card.Red end)
    local left = 2 - player:usedEffectTimes(self.skill_name, Player.HistoryPhase)
    if #reds == 0 or #reds > left or table.find(reds, function(id) return Fk:getCardById(id).trueName == "peach" end) then
      return nil
    end
    ai:sortCards(reds, "keep_value")
    local to
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if blackCount(p) > 0 and (to == nil or (ai:isFriend(p) and not ai:isFriend(to))) then to = p end
    end
    if not to then return nil end
    return { { reds[1] }, { to } }, 40
  end,
})
-- the receiver hands back its cheapest black card
skill:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
-- targeted by an enemy's slash / harmful trick: discard the cheapest black card to nullify it
local good_tricks = { ex_nihilo = true, amazing_grace = true, god_salvation = true }
skill:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local from = ai.room:getPlayerById(tonumber(parts[3] or ""))
    if not (from and ai:isEnemy(from)) then return {}, 0 end
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if use and good_tricks[use.data.card.trueName] then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return skill
