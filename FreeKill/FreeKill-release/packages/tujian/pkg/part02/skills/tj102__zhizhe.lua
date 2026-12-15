-- General: 武诸葛亮 (tj102__wuzhugeliang) / Skill: 智哲 (tj102__zhizhe)
-- adapted from tenyear/pkg/tenyear_sp/skills/zhizhe.lua (FreeKill community package, GPL-3.0)
local tj102__zhizhe = fk.CreateSkill {
  name = "tj102__zhizhe",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["tj102__zhizhe"] = "智哲",
  [":tj102__zhizhe"] = "限定技，出牌阶段，你可以选择一张手牌，从游戏外获得一张与之相同的牌。当此牌因你使用或打出而进入弃牌堆时，你获得之且本回合不能再使用或打出此牌，否则其销毁。",

  ["#tj102__zhizhe"] = "智哲：获得一张手牌的复制！",
  ["@@tj102__zhizhe-inhand"] = "智哲",

}


tj102__zhizhe:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj102__zhizhe",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(tj102__zhizhe.name, Player.HistoryGame) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local c = Fk:getCardById(effect.cards[1], true)
    local card = room:printCard(c.name, c.suit, c.number)
    room:addTableMark(player, "tj102__zhizhe_cards", card.id)
    room:obtainCard(player, card, false, fk.ReasonJustMove, player, tj102__zhizhe.name, "@@tj102__zhizhe-inhand")
  end
})

tj102__zhizhe:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    local printed = player:getTableMark("tj102__zhizhe_cards")
    if #printed > 0 then
      local room = player.room
      local toObtain, toConfirm, toDestroy = {}, {}, {}
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(printed, info.cardId) and table.contains(room.discard_pile, info.cardId) then
              table.insertIfNeed(toDestroy, info.cardId)
            end
          end
        end
      end
      if #toDestroy == 0 then return false end
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and move.from == nil then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.Processing and
              (move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonResponse) and
              table.contains(room.discard_pile, info.cardId) then
              table.insert(toConfirm, info.cardId)
            end
          end
        end
      end
      if #toConfirm > 0 then
        local move_event = room.logic:getCurrentEvent()
        local parent_event = move_event.parent
        if parent_event.event == GameEvent.UseCard or parent_event.event == GameEvent.RespondCard then
          local use = parent_event.data ---@type UseCardData|RespondCardData
          if use.from == player and not player.dead and use.subcardsFromInfo then
            for _, info in ipairs(use.subcardsFromInfo) do
              if table.removeOne(toConfirm, info.cardId) and info.from == player and
                (info.beforeCard:getMark("@@tj102__zhizhe-inhand") > 0) then
                table.insert(toObtain, info.cardId)
              end
            end
          end
        end
        toObtain = room.logic:moveCardsHoldingAreaCheck(toObtain)
      end
      -- every other way into the discard pile destroys the copy
      toDestroy = table.filter(toDestroy, function (id)
        return not table.contains(toObtain, id)
      end)
      event:setCostData(self, { cards = toObtain, extra_data = toDestroy })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    if #dat.cards > 0 then
      room:obtainCard(player, dat.cards, true, fk.ReasonJustMove, player,
        tj102__zhizhe.name, {"@@tj102__zhizhe-inhand", 1, "tj102__zhizhe-inhand-turn", 1})
    end
    local destroy = table.filter(dat.extra_data, function (id)
      return table.contains(room.discard_pile, id)
    end)
    if #destroy > 0 then
      for _, id in ipairs(destroy) do
        room:removeTableMark(player, "tj102__zhizhe_cards", id)
      end
      room:moveCardTo(destroy, Card.Void, nil, fk.ReasonJustMove, tj102__zhizhe.name, nil, true)
    end
  end,
})

tj102__zhizhe:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return table.find(Card:getIdList(card), function(id)
      return Fk:getCardById(id, true):getMark("tj102__zhizhe-inhand-turn") ~= 0
    end)
  end,
  prohibit_response = function(self, player, card)
    return table.find(Card:getIdList(card), function(id)
      return Fk:getCardById(id, true):getMark("tj102__zhizhe-inhand-turn") ~= 0
    end)
  end,
})

-- AI: the copy comes back every time it is used, so copy the best reusable card as soon as there is a good one
local zhizhe_rank = { ex_nihilo = 6, peach = 5, snatch = 4, duel = 3, dismantlement = 3, slash = 2, analeptic = 2 }
tj102__zhizhe:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 10,
  think = function(self, ai)
    local best, rank = nil, 1
    for _, id in ipairs(ai:getEnabledCards()) do
      local r = zhizhe_rank[Fk:getCardById(id).trueName] or 0
      if r > rank then best, rank = id, r end
    end
    if best then return { { best }, {} }, 40 * rank end
  end,
})

return tj102__zhizhe
