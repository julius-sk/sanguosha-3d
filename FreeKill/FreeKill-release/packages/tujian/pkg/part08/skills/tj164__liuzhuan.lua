-- General: 刘巴 (tj164__liuba)
-- Skill: 流转 (tj164__liuzhuan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/liuzhuan.lua

local liuzhuan = fk.CreateSkill {
  name = "tj164__liuzhuan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj164__liuzhuan"] = "流转",
  [":tj164__liuzhuan"] = "锁定技，当其他角色于其回合内的摸牌阶段外获得牌后需明置这些牌直到其回合结束，本回合内：1.其不能对你使用这些牌；2.当这些牌进入弃牌堆时，你获得之。",

  ["@@tj164__liuzhuan-inhand-turn"] = "流转",
}

local lz_mark = "@@tj164__liuzhuan-inhand-turn"
local record = "tj164__liuzhuan_record-turn"

liuzhuan:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(liuzhuan.name) then
      local room = player.room
      local current = room.current
      if current == nil or current == player or current.phase == Player.NotActive then return end
      local toMarked, toObtain = {}, {}
      for _, move in ipairs(data) do
        if current.phase ~= Player.Draw and move.to == current and move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(current:getCardIds("h"), info.cardId) then
              table.insert(toMarked, info.cardId)
            end
          end
        end
        local mark = player:getTableMark(record)
        if move.toArea == Card.DiscardPile and #mark > 0 then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea ~= Card.DiscardPile and table.contains(mark, info.cardId) and
              table.contains(room.discard_pile, info.cardId) then
              table.insertIfNeed(toObtain, info.cardId)
            end
          end
        end
      end
      toObtain = room.logic:moveCardsHoldingAreaCheck(toObtain)
      if #toMarked > 0 or #toObtain > 0 then
        event:setCostData(self, { extra_data = { toMarked, toObtain } })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local toMarked = table.simpleClone(event:getCostData(self).extra_data[1])
    local toObtain = table.simpleClone(event:getCostData(self).extra_data[2])
    local mark = player:getTableMark(record)
    table.insertTableIfNeed(mark, toMarked)
    for _, id in ipairs(toObtain) do
      table.removeOne(mark, id)
    end
    room:setPlayerMark(player, record, mark)
    for _, id in ipairs(toMarked) do
      -- the mark both shows the card to everyone (see visibility effect) and tags it
      room:setCardMark(Fk:getCardById(id), lz_mark, 1)
    end
    if #toObtain > 0 then
      room:moveCardTo(toObtain, Card.PlayerHand, player, fk.ReasonJustMove, liuzhuan.name, nil, true, player)
    end
  end,

  can_refresh = function(self, event, target, player, data)
    return #player:getTableMark(record) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark(record)
    for _, move in ipairs(data) do
      if move.to ~= room.current and (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip) then
        for _, info in ipairs(move.moveInfo) do
          table.removeOne(mark, info.cardId)
        end
      end
    end
    room:setPlayerMark(player, record, mark)
  end,
})

liuzhuan:addLoseEffect(function (self, player, is_death)
  local room = player.room
  local mark = player:getTableMark(record)
  for _, id in ipairs(mark) do
    local card = Fk:getCardById(id)
    if card:getMark(lz_mark) > 0 and
      table.every(room.alive_players, function (p)
        return not table.contains(p:getTableMark(record), id)
      end) then
      room:setCardMark(card, lz_mark, 0)
    end
  end
end)

liuzhuan:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    if from and to:hasSkill(liuzhuan.name) then
      local mark = to:getTableMark(record)
      if #mark == 0 then return false end
      for _, id in ipairs(Card:getIdList(card)) do
        if table.contains(mark, id) and table.contains(from:getCardIds("he"), id) then
          return true
        end
      end
    end
  end,
})

-- "明置": the marked cards are visible to everyone while they stay in hand this turn
liuzhuan:addEffect("visibility", {
  card_visible = function(self, player, card)
    if card:getMark(lz_mark) > 0 then
      return true
    end
  end,
})

return liuzhuan
