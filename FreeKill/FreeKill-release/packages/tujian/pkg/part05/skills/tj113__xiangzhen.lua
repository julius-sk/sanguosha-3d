-- General: 谋祝融 (tj113__mouzhurong) / Skill: 象阵
-- 原创实现。判断：
--   * 加入牌堆的四张【南蛮入侵】的花色点数牌面没写，这里取 ♠7 ♠K ♣7 ♣K；
--   * 「游戏开始分配完手牌后」= 游戏开始时（起始手牌已发完）；
--   * 「若有角色因此进入过濒死」：这张加入的【南蛮入侵】结算中有角色进入濒死，结算后移出游戏。
local xiangzhen = fk.CreateSkill {
  name = "tj113__xiangzhen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj113__xiangzhen"] = "象阵",
  [":tj113__xiangzhen"] = "锁定技，【南蛮入侵】对你无效；当其他角色使用的【南蛮入侵】结算结束后，你获得之；当【南蛮入侵】因弃置进入弃牌堆时，你摸两张牌。游戏开始分配完手牌后，你将游戏外四张【南蛮入侵】加入牌堆并洗牌。加入牌堆的【南蛮入侵】结算完成时，若有角色因此进入过濒死，将此【南蛮入侵】从游戏中移除。",
}

xiangzhen:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiangzhen.name) and data.to == player and data.card.trueName == "savage_assault"
  end,
  on_use = function(self, event, target, player, data)
    data.nullified = true
  end,
})

xiangzhen:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiangzhen.name) and target ~= player and data.card.trueName == "savage_assault" and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, xiangzhen.name)
  end,
})

xiangzhen:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(xiangzhen.name) then return false end
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId).trueName == "savage_assault" then return true end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, xiangzhen.name)
  end,
})

xiangzhen:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiangzhen.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, spec in ipairs{ { Card.Spade, 7 }, { Card.Spade, 13 }, { Card.Club, 7 }, { Card.Club, 13 } } do
      table.insert(ids, room:printCard("savage_assault", spec[1], spec[2]).id)
    end
    local added = room:getTag("tj113__added") or {}
    table.insertTable(added, ids)
    room:setTag("tj113__added", added)
    room:moveCardTo(ids, Card.DrawPile, nil, fk.ReasonPut, xiangzhen.name)
    room:shuffleDrawPile()
  end,
})

-- 加入的【南蛮入侵】结算中有人进入濒死：结算后移出游戏（不需要祝融仍在场）
xiangzhen:addEffect(fk.EnterDying, {
  can_refresh = function(self, event, target, player, data)
    if target ~= player then return false end
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    return e and e.data.card.trueName == "savage_assault" and
      table.contains(player.room:getTag("tj113__added") or {}, e.data.card:getEffectiveId())
  end,
  on_refresh = function(self, event, target, player, data)
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    e.data.extra_data = e.data.extra_data or {}
    e.data.extra_data.tj113__remove = true
  end,
})

xiangzhen:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.tj113__remove
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local id = data.card:getEffectiveId()
    if id and room:getCardArea(id) ~= Card.Void then
      room:moveCardTo(id, Card.Void, nil, fk.ReasonJustMove, xiangzhen.name)
    end
  end,
})

return xiangzhen
