-- General: 张瑾云 (tj167__zhangjinyun)
-- Skill: 继椒 (tj167__jijiao)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jijiao.lua (GPL-3.0)
local tj167__jijiao = fk.CreateSkill {
  name = "tj167__jijiao",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj167__jijiao"] = "继椒",
  [":tj167__jijiao"] = "限定技，出牌阶段，你可以令一名角色获得弃牌堆中本局游戏你使用和弃置的所有普通锦囊牌（这些牌不能被【无懈可击】响应）。每回合结束后，若本回合牌堆洗过牌或有角色死亡，此技能视为未发动过。",

  ["#tj167__jijiao"] = "继椒：令一名角色获得弃牌堆中你使用或弃置的所有普通锦囊牌！",
  ["@@tj167__jijiao-inhand"] = "继椒",
}

tj167__jijiao:addEffect("active", {
  name = tj167__jijiao.name,
  prompt = "#tj167__jijiao",
  anim_type = "drawcard",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj167__jijiao.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local ids = {}
    room.logic:getEventsByRule(GameEvent.MoveCards, 1, function (e)
      local use_event = e:findParent(GameEvent.UseCard)
      if use_event and use_event.data.from == player then
        for _, move in ipairs(e.data) do
          if move.moveReason == fk.ReasonUse and move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId):isCommonTrick() and table.contains(Card:getIdList(use_event.data.card), info.cardId) then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          end
        end
      else
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId):isCommonTrick() and
                (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          end
        end
      end
    end, 0)
    ids = table.filter(ids, function (id)
      return table.contains(room.discard_pile, id)
    end)
    if #ids > 0 then
      room:obtainCard(target, ids, false, fk.ReasonJustMove, target, tj167__jijiao.name, "@@tj167__jijiao-inhand")
    end
  end,
})

tj167__jijiao:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tj167__jijiao.name) and player:usedSkillTimes(tj167__jijiao.name, Player.HistoryGame) > 0 and
      (player:getMark("tj167__jijiao-turn") > 0 or
      #player.room.logic:getEventsOfScope(GameEvent.Death, 1, Util.TrueFunc, Player.HistoryTurn) > 0)
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory("tj167__jijiao", 0, Player.HistoryGame)
  end,
})
tj167__jijiao:addEffect(fk.AfterDrawPileShuffle, {
  can_refresh = Util.TrueFunc,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj167__jijiao-turn", 1)
  end,
})

tj167__jijiao:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return data.card:getMark("@@tj167__jijiao-inhand") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.unoffsetableList = table.simpleClone(player.room.players)
  end,
})

-- AI：弃牌堆里能拿回的普通锦囊（与技能里的统计同规则）至少 2 张才发动，给自己。
local function countJijiao(room, player)
  local ids = {}
  room.logic:getEventsByRule(GameEvent.MoveCards, 1, function(e)
    local use_event = e:findParent(GameEvent.UseCard)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile and
          ((use_event and use_event.data.from == player and move.moveReason == fk.ReasonUse) or
          (not use_event and move.from == player and move.moveReason == fk.ReasonDiscard)) then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId):isCommonTrick() and table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
  end, 0)
  return #ids
end
tj167__jijiao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if not table.contains(ai:getEnabledTargets(), ai.player) then return end
    local n = countJijiao(ai.room, ai.player)
    if n >= 2 then return { {}, { ai.player } }, 60 * n end
  end,
})

return tj167__jijiao
