
local wubang = fk.CreateSkill {
  name = "wubang",
}

Fk:loadTranslationTable{
  ["wubang"] = "舞棒",
  [":wubang"] = "出牌阶段内限一次，你使用伤害牌指定目标时，可以弃置任意张花色不同的牌，然后根据你弃置的牌数依次执行以下选项：<br>"..
  "1张：随机获得目标角色手牌中一张你没有的花色的牌；<br>2张：可多选一个目标；<br>3张：此牌伤害+1；<br>4张：你本回合获得的牌不计手牌上限。",

  ["#wubang-invoke"] = "舞棒：你可以弃置任意张花色不同的牌，根据张数执行效果",
  ["#wubang-choose"] = "舞棒：你可以为此%arg额外指定一个目标",
  ["@@wubang-inhand-turn"] = "不计上限",

  ["$wubang1"] = "你要和我跳支舞吗？",
  ["$wubang2"] = "谁说女生打起人来不疼的？",
}

wubang:addAuxActiveSkill("#wubang_active", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    if not player:prohibitDiscard(to_select) and Fk:getCardById(to_select).suit ~= Card.NoSuit then
      if #selected == 0 then
        return true
      else
        return table.every(selected, function(id)
          return Fk:getCardById(to_select):compareSuitWith(Fk:getCardById(id), true)
        end)
      end
    end
  end,
})

wubang:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wubang.name) and
      player.phase == Player.Play and data.card.is_damage_card and not player:isNude() and
      player:usedSkillTimes(wubang.name, Player.HistoryPhase) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#wubang_active",
      prompt = "#wubang-invoke",
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    room:throwCard(cards, wubang.name, player, player)
    if player.dead then return end
    local suits = { Card.Spade, Card.Heart, Card.Club, Card.Diamond }
    for _, id in ipairs(player:getCardIds("h")) do
      table.removeOne(suits, Fk:getCardById(id).suit)
    end
    if #suits > 0 then
      local ids = {}
      for _, p in ipairs(data.tos) do
        if p ~= player then
          for _, id in ipairs(p:getCardIds("h")) do
            if table.contains(suits, Fk:getCardById(id).suit) then
              table.insert(ids, id)
            end
          end
        end
      end
      if #ids > 0 then
        room:moveCardTo(room:tableRandomPick(ids), Card.PlayerHand, player, fk.ReasonPrey, wubang.name, nil, false, player)
      end
    end
    if #cards >= 2 and not player.dead and #data:getExtraTargets() > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = data:getExtraTargets(),
        min_num = 1,
        max_num = 1,
        skill_name = wubang.name,
        prompt = "#wubang-choose:::" .. data.card:toLogString(),
        cancelable = true,
      })
      if #to > 0 then
        data:addTarget(to[1])
      end
    end
    if #cards >= 3 then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
    if #cards >= 4 and not player.dead then
      room:setPlayerMark(player, "wubang-turn", 1)
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.to == player and move.toArea == Card.PlayerHand then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(player:getCardIds("h"), info.cardId) then
                room:setCardMark(Fk:getCardById(info.cardId), "@@wubang-inhand-turn", 1)
              end
            end
          end
        end
      end, Player.HistoryTurn)
    end
  end,
})

wubang:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:getMark("wubang-turn") > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            room:setCardMark(Fk:getCardById(info.cardId), "@@wubang-inhand-turn", 1)
          end
        end
      end
    end
  end,
})

wubang:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return player:getMark("wubang-turn") > 0 and card:getMark("@@wubang-inhand-turn") > 0
  end,
})

return wubang
