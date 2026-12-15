-- General: 顾雍 (tj221__guyong)
-- Skill: 慎行 (tj221__shenxing)
-- adapted from tenyear/pkg/tenyear_ex/skills/shenxing.lua

local shenxing = fk.CreateSkill{
  name = "tj221__shenxing",
}

Fk:loadTranslationTable{
  ["tj221__shenxing"] = "慎行",
  [":tj221__shenxing"] = "出牌阶段，你可以弃置X张牌然后摸两张牌，若弃置牌花色相同，所有角色本回合无法使用该花色的牌且你本回合下次使用牌无距离次数限制。（X为此前本阶段此技能发动次数）",

  ["#tj221__shenxing"] = "慎行：你可以弃置%arg张牌，摸两张牌",
  ["@tj221__shenxing-turn"] = "慎行",
  ["@@tj221__shenxing_free-turn"] = "慎行 无限制",
}

shenxing:addEffect("active", {
  anim_type = "drawcard",
  card_num = function(self, player)
    return player:usedSkillTimes(shenxing.name, Player.HistoryPhase)
  end,
  target_num = 0,
  prompt = function(self, player)
    return "#tj221__shenxing:::"..player:usedSkillTimes(shenxing.name, Player.HistoryPhase)
  end,
  can_use = function(self, player)
    local n = player:usedSkillTimes(shenxing.name, Player.HistoryPhase)
    return #table.filter(player:getCardIds("he"), function(id)
      return not player:prohibitDiscard(id)
    end) >= n
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < player:usedSkillTimes(shenxing.name, Player.HistoryPhase) and
      not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local suit
    if #effect.cards > 0 then
      suit = Fk:getCardById(effect.cards[1]).suit
      if suit == Card.NoSuit or table.find(effect.cards, function(id)
        return Fk:getCardById(id).suit ~= suit
      end) then
        suit = nil
      end
    end
    local suit_str = suit and Fk:getCardById(effect.cards[1]):getSuitString(true)
    if #effect.cards > 0 then
      room:throwCard(effect.cards, shenxing.name, player, player)
    end
    if player.dead then return end
    player:drawCards(2, shenxing.name)
    if suit_str then
      for _, p in ipairs(room.alive_players) do
        room:addTableMarkIfNeed(p, "@tj221__shenxing-turn", suit_str)
      end
      if not player.dead then
        room:setPlayerMark(player, "@@tj221__shenxing_free-turn", 1)
      end
    end
  end,
})

shenxing:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and card.suit ~= Card.NoSuit and
      table.contains(player:getTableMark("@tj221__shenxing-turn"), card:getSuitString(true))
  end,
})

shenxing:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and player:getMark("@@tj221__shenxing_free-turn") > 0
  end,
  bypass_distances = function(self, player, skill, card)
    return card and player:getMark("@@tj221__shenxing_free-turn") > 0
  end,
})

-- "next card used this turn" consumes the bonus
shenxing:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj221__shenxing_free-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
    player.room:setPlayerMark(player, "@@tj221__shenxing_free-turn", 0)
  end,
})

-- AI：第一次（不弃牌）白摸两张必用；第二次弃一张换两张：挑自己手里同花色最少的那张
-- （单张必然「花色相同」，该花色本回合全员禁用，所以别禁掉自己要用的花色）；第三次起不用。
shenxing:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    local player = ai.player
    local n = player:usedSkillTimes(self.skill_name, Player.HistoryPhase)
    if n == 0 then return { {}, {} }, 100 end
    if n > 1 then return nil end
    local best, best_cost
    for _, id in ipairs(ai:getEnabledCards()) do
      local suit = Fk:getCardById(id).suit
      local same = #table.filter(player:getCardIds("h"), function(h)
        return h ~= id and Fk:getCardById(h).suit == suit
      end)
      local cost = same * 20 + ai:getCardValue(id, "keep_value")
      if same <= 1 and (not best or cost < best_cost) then best, best_cost = id, cost end
    end
    if not best then return nil end
    return { { best }, {} }, 30
  end,
})

return shenxing
