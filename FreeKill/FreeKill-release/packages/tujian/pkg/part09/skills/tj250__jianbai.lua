-- General: 族陆郁生 (tj250__zuluyusheng) / Skill: 坚白
-- adapted from ol/pkg/menfa/skills/jianbai.lua
local jianbai = fk.CreateSkill{
  name = "tj250__jianbai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj250__jianbai"] = "坚白",
  [":tj250__jianbai"] = "锁定技，当你每回合首次使用一种类别的牌后，你选择一种花色，重铸其余花色的牌；当前回合结束时，你交给一名其他角色一张牌，然后摸X张牌（X为此牌花色本回合被选择的次数）。",

  ["@tj250__jianbai-turn"] = "坚白",
  ["#tj250__jianbai-ask"] = "坚白：保留一个花色，重铸其余牌",
  ["#tj250__jianbai-give"] = "坚白：交给一名其他角色一张牌，摸对应张数的牌",

}

jianbai:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jianbai.name) and not player:isNude() then
      local room = player.room
      local use_event = room.logic:getCurrentEvent()
      local mark_name = "tj250__jianbai_" .. data.card:getTypeString() .. "-turn"
      local mark = player:getMark(mark_name)
      if mark == 0 then
        room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
          local last_use = e.data
          if last_use.from == player and last_use.card.type == data.card.type then
            mark = e.id
            room:setPlayerMark(player, mark_name, mark)
            return true
          end
          return false
        end, Player.HistoryTurn)
      end
      return mark == use_event.id
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "log_spade", "log_club", "log_heart", "log_diamond" }
    local choices = {}
    local choice_map = { {}, {}, {}, {}, {} } ---@type integer[][]
    for _, id in ipairs(player:getCardIds("he")) do
      table.insert(choice_map[Fk:getCardById(id).suit], id)
    end
    for i, c in ipairs(all_choices) do
      if #choice_map[i] > 0 then
        table.insert(choices, c)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = jianbai.name,
      prompt = "#tj250__jianbai-ask",
    })
    local index = table.indexOf(all_choices, choice)
    local remains = table.remove(choice_map, index)
    -- count how many times each suit has been chosen this turn (key: suit index as string)
    local map = player:getTableMark("tj250__jianbai-turn")
    map[tostring(index)] = (map[tostring(index)] or 0) + 1
    room:setPlayerMark(player, "tj250__jianbai-turn", map)
    local cards = table.connect(table.unpack(choice_map))
    if #cards > 0 then
      room:recastCard(cards, player, jianbai.name)
    end
  end,
})

jianbai:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(jianbai.name) and
      player:getMark("@tj250__jianbai-turn") ~= 0 and not player:isNude() and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".",
      skill_name = jianbai.name,
      prompt = "#tj250__jianbai-give",
      cancelable = false,
    })
    local n = player:getTableMark("tj250__jianbai-turn")[tostring(Fk:getCardById(card[1]).suit)] or 0
    room:moveCardTo(card, Card.PlayerHand, to[1], fk.ReasonGive, jianbai.name, nil, false, player)
    if not player.dead and n > 0 then
      player:drawCards(n, jianbai.name)
    end
  end,
})

jianbai:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(jianbai.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "@tj250__jianbai-turn", data.card:getTypeString().."_char")
  end,
})

-- AI: keep the suit holding the most (equipment counts triple), ties to a suit already chosen this turn
local SUIT_LIST = { "log_spade", "log_club", "log_heart", "log_diamond" }
jianbai:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player = ai.player
    local map = player:getTableMark("tj250__jianbai-turn")
    local best, score = ai.data[1][1], -1
    for _, c in ipairs(ai.data[1]) do
      local suit = table.indexOf(SUIT_LIST, c)
      local s = 0
      for _, id in ipairs(player:getCardIds("he")) do
        if Fk:getCardById(id).suit == suit then
          s = s + (table.contains(player:getCardIds("e"), id) and 3 or 1)
        end
      end
      s = s + 0.5 * (map[tostring(suit)] or 0)
      if s > score then best, score = c, s end
    end
    return { best }, 1
  end,
})

-- AI (turn end give): the card whose suit was chosen most (most draws), cheapest first; to the poorest friend
jianbai:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local map = ai.player:getTableMark("tj250__jianbai-turn")
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local best, n = nil, -1
    for _, id in ipairs(cards) do
      local k = map[tostring(Fk:getCardById(id).suit)] or 0
      if k > n then best, n = id, k end
    end
    if not best then return nil, 0 end
    return { best }, 1
  end,
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    best = best or targets[1]
    if not best then return nil, 0 end
    return { best }, 1
  end,
})

jianbai:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    local types = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.from == player then
        table.insertIfNeed(types, use.card:getTypeString().."_char")
      end
    end, Player.HistoryTurn)
    if #types > 0 then
      room:setPlayerMark(player, "@tj250__jianbai-turn", types)
    end
  end
end)

jianbai:addLoseEffect(function (self, player)
  local room = player.room
  room:setPlayerMark(player, "@tj250__jianbai-turn", 0)
  room:setPlayerMark(player, "tj250__jianbai-turn", 0)
end)

return jianbai
