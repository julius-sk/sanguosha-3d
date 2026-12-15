-- General: 刘巴 (tj164__liuba)
-- Skill: 铸币 (tj164__zhubi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhubi.lua (trigger), effect is original

local zhubi = fk.CreateSkill {
  name = "tj164__zhubi",
}

Fk:loadTranslationTable{
  ["tj164__zhubi"] = "铸币",
  [":tj164__zhubi"] = "当♦牌因弃置而置入弃牌堆时，你可以展示牌堆顶的一张牌，然后除非其进入弃牌堆后，其始终视为♥的【无中生有】。",

  ["#tj164__zhubi-invoke"] = "铸币：是否展示牌堆顶的一张牌，令其视为<font color='red'>♥</font>【无中生有】直到其进入弃牌堆？",
  ["@@tj164__zhubi"] = "铸币",
}

local coin_mark = "@@tj164__zhubi"

zhubi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhubi.name) then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId, true).suit == Card.Diamond then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhubi.name,
      prompt = "#tj164__zhubi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:getNCards(1)[1]
    if not id then return end
    room:showCards({ id })
    room:setCardMark(Fk:getCardById(id, true), coin_mark, 1)
  end,
})

-- remove the mark once the card has entered the discard pile
zhubi:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not player:hasSkill(zhubi.name, true, true) then return false end
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId, true):getMark(coin_mark) > 0 then
            return true
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          local card = Fk:getCardById(info.cardId, true)
          if card:getMark(coin_mark) > 0 then
            room:setCardMark(card, coin_mark, 0)
          end
        end
      end
    end
  end,
})

zhubi:addEffect("filter", {
  card_filter = function(self, card, player, isJudgeEvent)
    return card:getMark(coin_mark) > 0
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("ex_nihilo", Card.Heart, card.number)
  end,
})

-- 牌堆顶那张变成【无中生有】，下一个摸牌的人拿到：猜下一个摸牌的是友方才发动
zhubi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local cur = ai.room.current
    if not cur then return false end
    local drawer = cur
    if cur.phase > Player.Play or cur.phase == Player.NotActive then
      drawer = cur:getNextAlive()
    end
    return ai:isFriend(drawer)
  end,
})

return zhubi
