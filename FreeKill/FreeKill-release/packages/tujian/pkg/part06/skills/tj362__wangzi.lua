-- General: tj362__houzhaoning (侯昭宁)  Skill: tj362__wangzi (望姿)
-- original
local wangzi = fk.CreateSkill{
  name = "tj362__wangzi",
}

Fk:loadTranslationTable{
  ["tj362__wangzi"] = "望姿",
  [":tj362__wangzi"] = "每轮限一次，其他角色的出牌阶段开始时，你可以弃置至多五张牌，令其从牌堆获得等量黑色牌，其此阶段使用这些牌后你与其各摸一张牌。",

  ["#tj362__wangzi-invoke"] = "望姿：你可以弃置至多五张牌，令 %dest 从牌堆获得等量黑色牌",
  ["@@tj362__wangzi-inhand-phase"] = "望姿",
}

wangzi:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wangzi.name) and target ~= player and target.phase == Player.Play and
      not target.dead and not player:isNude() and
      player:usedSkillTimes(wangzi.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 5,
      include_equip = true,
      skill_name = wangzi.name,
      cancelable = true,
      prompt = "#tj362__wangzi-invoke::" .. target.id,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    room:throwCard(cards, wangzi.name, player, player)
    if target.dead then return end
    local ids = room:getCardsFromPileByRule(".|.|spade,club", #cards, "drawPile")
    if #ids > 0 then
      room:setPlayerMark(target, "tj362__wangzi_src-phase", player.id)
      room:moveCardTo(ids, Card.PlayerHand, target, fk.ReasonJustMove, wangzi.name, nil, true, target,
        "@@tj362__wangzi-inhand-phase")
    end
  end,
})

wangzi:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj362__wangzi_src-phase") ~= 0 and player.phase == Player.Play and
      table.find(Card:getIdList(data.card), function(id)
        return Fk:getCardById(id):getMark("@@tj362__wangzi-inhand-phase") > 0
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj362__wangzi_src = player:getMark("tj362__wangzi_src-phase")
  end,
})

wangzi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.extra_data and data.extra_data.tj362__wangzi_src == player.id and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, wangzi.name)
    if not target.dead then
      target:drawCards(1, wangzi.name)
    end
  end,
})

-- AI (batch3): for a friend only: discard up to 2 cheapest cards (keep at least one card).
wangzi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or "") or -1)
    if not (to and ai:isFriend(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local n = math.min(2, #cards - 1)
    if n < 1 then return {}, 0 end
    return table.slice(cards, 1, n + 1), 1
  end,
})

return wangzi
