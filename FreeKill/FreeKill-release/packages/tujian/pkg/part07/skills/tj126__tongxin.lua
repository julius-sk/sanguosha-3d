-- General: 界关兴&张苞 (tj126__jieguanxingzhangbao) / Skill: 同心 (tj126__tongxin)
-- 图鉴原创（官方各版「同心」都是攻击范围类效果，文字不同）
local tongxin = fk.CreateSkill{
  name = "tj126__tongxin",
}

Fk:loadTranslationTable{
  ["tj126__tongxin"] = "同心",
  [":tj126__tongxin"] = "出牌阶段限一次，你可以展示一张牌然后获得场上所有花色与其相同的装备牌。",

  ["#tj126__tongxin"] = "同心：展示一张牌，获得场上所有与其花色相同的装备牌",
}

tongxin:addEffect("active", {
  anim_type = "control",
  prompt = "#tj126__tongxin",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tongxin.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local suit = Fk:getCardById(effect.cards[1]).suit
    player:showCards(effect.cards)
    if player.dead or suit == Card.NoSuit then return end
    local moves = {}
    for _, p in ipairs(room:getAlivePlayers()) do
      local ids = table.filter(p:getCardIds("e"), function(id)
        return Fk:getCardById(id).suit == suit
      end)
      if #ids > 0 then
        table.insert(moves, {
          ids = ids,
          from = p,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonPrey,
          proposer = player,
          skillName = tongxin.name,
          moveVisible = true,
        })
      end
    end
    if #moves > 0 then
      room:moveCards(table.unpack(moves))
    end
  end,
})

-- AI (batch3): show the cheapest card of the suit that takes the most enemy equips (friends' equips count against).
tongxin:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local best, best_val = nil, 0
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    for _, id in ipairs(cards) do
      local suit = Fk:getCardById(id).suit
      local v = 0
      for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
        for _, eid in ipairs(p:getCardIds("e")) do
          if Fk:getCardById(eid).suit == suit and suit ~= Card.NoSuit then
            v = v + (ai:isEnemy(p) and 100 or -100)
          end
        end
      end
      if v > best_val then best, best_val = { { id }, {} }, v end
    end
    return best, best_val
  end,
})

return tongxin
