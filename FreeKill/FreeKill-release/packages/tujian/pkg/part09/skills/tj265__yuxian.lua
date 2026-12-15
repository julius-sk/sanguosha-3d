-- General: 徐馨 (tj265__xuxin) / Skill: 育贤
-- adapted from tenyear/pkg/tenyear_huicui/skills/yuxian.lua
local yuxian = fk.CreateSkill {
  name = "tj265__yuxian",
}

Fk:loadTranslationTable{
  ["tj265__yuxian"] = "育贤",
  [":tj265__yuxian"] = "每轮开始时，你可以依次展示至多四张手牌并记录其花色；当其他角色于其出牌阶段内使用前四张牌时，若此牌花色与你对应顺序的记录花色相同，你可以与其各摸一张牌,然后你本轮的手牌上限+1。",

  ["#tj265__yuxian-invoke"] = "育贤：你可以与 %dest 各摸一张牌，然后你本轮手牌上限+1",
  ["#tj265__yuxian-choose"] = "育贤：依次展示至多四张手牌，并按顺序记录花色",
  ["@tj265__yuxian-round"] = "育贤",
}

-- recorded suits (ordered list of Card.Suit integers) live in the hidden mark "tj265__yuxian_suits-round";
-- "@tj265__yuxian-round" is only the visible text
yuxian:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(yuxian.name) and data.card.suit ~= Card.NoSuit and target ~= player and
      target == player.room.current and target.phase == Player.Play and not target.dead then
      local suits = player:getTableMark("tj265__yuxian_suits-round")
      if #suits == 0 then return false end
      local logic = player.room.logic
      local use_events = logic:getEventsOfScope(GameEvent.UseCard, 4, function(e)
        return e.data.from == target
      end, Player.HistoryPhase)
      local index = table.indexOf(use_events, logic:getCurrentEvent():findParent(GameEvent.UseCard, true))
      return index ~= -1 and data.card.suit == suits[index]
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = yuxian.name,
      prompt = "#tj265__yuxian-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, yuxian.name)
    if not target.dead then
      target:drawCards(1, yuxian.name)
    end
    if not player.dead then
      player.room:addPlayerMark(player, "tj265__yuxian_maxcards-round", 1)
    end
  end,
})

yuxian:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuxian.name) and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 4,
      include_equip = false,
      skill_name = yuxian.name,
      prompt = "#tj265__yuxian-choose",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    local suits, str = {}, ""
    for _, id in ipairs(cards) do
      local card = Fk:getCardById(id)
      table.insert(suits, card.suit)
      str = str .. Fk:translate(card:getSuitString(true))
    end
    room:setPlayerMark(player, "tj265__yuxian_suits-round", suits)
    room:setPlayerMark(player, "@tj265__yuxian-round", str)
    player:showCards(cards)
  end,
})

yuxian:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark("tj265__yuxian_maxcards-round")
  end,
})

yuxian:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "tj265__yuxian_suits-round", 0)
  room:setPlayerMark(player, "@tj265__yuxian-round", 0)
end)

-- AI：每轮开始展示四张（不足则全部）最不值钱的手牌，尽量花色各不相同（也给愍善留更多可声明花色）；
-- 各摸一张只对队友发动
yuxian:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local pick, seen = {}, {}
    for _, id in ipairs(cards) do
      local s = Fk:getCardById(id).suit
      if #pick < 4 and not seen[s] then seen[s] = true table.insert(pick, id) end
    end
    for _, id in ipairs(cards) do
      if #pick < 4 and not table.contains(pick, id) then table.insert(pick, id) end
    end
    return pick, 1
  end,
})
yuxian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

return yuxian
