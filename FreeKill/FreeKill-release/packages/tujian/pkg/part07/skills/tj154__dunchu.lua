-- General: 李丰 (tj154__lifeng) / Skill: 囤储
-- original
local dunchu = fk.CreateSkill {
  name = "tj154__dunchu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj154__dunchu"] = "囤储",
  [":tj154__dunchu"] = "锁定技，游戏开始时，你将手牌摸至游戏人数的四倍张。你的手牌不能弃置与被弃置。准备阶段，若你的手牌数大于体力值，你本回合至多使用三张牌。",
  ["@tj154__dunchu-turn"] = "囤储 已用",
}

dunchu:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dunchu.name) and player:getHandcardNum() < 4 * #player.room.players
  end,
  on_use = function(self, event, target, player, data)
    local n = 4 * #player.room.players - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, dunchu.name)
    end
  end,
})

-- cannot discard own hand cards
dunchu:addEffect("prohibit", {
  prohibit_discard = function(self, player, card)
    if player:hasSkill(dunchu.name) then
      local ids = Card:getIdList(card)
      local hand = player:getCardIds("h")
      return table.find(ids, function(id) return table.contains(hand, id) end) ~= nil
    end
  end,
  prohibit_use = function(self, player, card)
    return player:getMark("tj154__dunchu_limit-turn") > 0 and player:getMark("@tj154__dunchu-turn") >= 3
  end,
})

-- hand cards cannot be discarded by anyone
dunchu:addEffect(fk.BeforeCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not player:hasSkill(dunchu.name) then return false end
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard then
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
    local ids = room:cancelMove(data, nil, function(move, info)
      return move.from == player and move.moveReason == fk.ReasonDiscard and info.fromArea == Card.PlayerHand
    end)
    if #ids > 0 then
      room:notifySkillInvoked(player, dunchu.name, "defensive")
      player:broadcastSkillInvoke(dunchu.name)
    end
  end,
})

dunchu:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dunchu.name) and player.phase == Player.Start and
      player:getHandcardNum() > player.hp
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj154__dunchu_limit-turn", 1)
  end,
})

dunchu:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj154__dunchu_limit-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj154__dunchu-turn", 1)
  end,
})

return dunchu
