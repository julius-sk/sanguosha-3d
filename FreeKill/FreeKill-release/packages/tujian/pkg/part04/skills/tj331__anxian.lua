-- General: 谋曹性 (tj331__moucaoxing)
-- Skill: 暗弦 (tj331__anxian)
-- original

local anxian = fk.CreateSkill{
  name = "tj331__anxian",
}

Fk:loadTranslationTable{
  ["tj331__anxian"] = "暗弦",
  [":tj331__anxian"] = "当你使用【杀】指定其他角色为目标时，其随机两张手牌背置；你获得其他角色弃置的背置牌；当你成为有背置牌角色使用牌的目标时，你可以明置其所有背置牌，取消之。",

  ["@@tj331__anxian-inhand"] = "背置",
  ["#tj331__anxian-invoke"] = "暗弦：你可以明置 %dest 的所有背置牌，取消 %arg 对你的目标",
}

-- "face-down" cards are hand cards carrying this mark; the owner also keeps an id list,
-- because "-inhand" card marks are already cleared when AfterCardsMove fires.
local card_mark = "@@tj331__anxian-inhand"
local record = "tj331__anxian_record"

anxian:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(anxian.name) and data.card.trueName == "slash" and
      data.to ~= player and not data.to.dead and
      table.find(data.to:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark(card_mark) == 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    local ids = table.filter(to:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark(card_mark) == 0
    end)
    ids = room:tableRandomPick(ids, math.min(2, #ids))
    for _, id in ipairs(ids) do
      room:setCardMark(Fk:getCardById(id), card_mark, 1)
      room:addTableMarkIfNeed(to, record, id)
    end
  end,
})

anxian:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(anxian.name) then return end
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.from and move.from ~= player and move.moveReason == fk.ReasonDiscard and
        move.toArea == Card.DiscardPile then
        local mark = move.from:getTableMark(record)
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and table.contains(mark, info.cardId) and
            table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    if #ids > 0 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(event:getCostData(self).cards, function(id)
      return table.contains(room.discard_pile, id)
    end)
    if #ids > 0 then
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, anxian.name, nil, true, player)
    end
  end,
})

-- forget face-down cards once they leave the hand (after the trigger above has looked at them)
anxian:addEffect(fk.AfterCardsMove, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    if #player:getTableMark(record) == 0 then return end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            return true
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = table.filter(player:getTableMark(record), function(id)
      return table.contains(player:getCardIds("h"), id)
    end)
    room:setPlayerMark(player, record, #mark > 0 and mark or 0)
  end,
})

anxian:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(anxian.name) and data.from and data.from ~= player and
      table.find(data.from:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark(card_mark) ~= 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = anxian.name,
      prompt = "#tj331__anxian-invoke::"..data.from.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    local ids = table.filter(from:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark(card_mark) ~= 0
    end)
    for _, id in ipairs(ids) do
      room:setCardMark(Fk:getCardById(id), card_mark, 0)
    end
    room:setPlayerMark(from, record, 0)
    from:showCards(ids)
    data:cancelCurrentTarget()
  end,
})

-- 用户裁定（2026-12-12）：背置牌对所有人都不可见，包括持有者自己。
anxian:addEffect("visibility", {
  global = true,
  card_visible = function(self, player, card, toChoose)
    if card:getMark(card_mark) ~= 0 and Fk:currentRoom():getCardArea(card.id) == Card.PlayerHand then
      return false
    end
  end,
})

-- AI：取消敌人对自己用的牌，或任何伤害牌
anxian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return false end
    local use = e.data
    return use.card.is_damage_card or (use.from and ai:isEnemy(use.from) and use.card.trueName ~= "peach")
  end,
})

return anxian
