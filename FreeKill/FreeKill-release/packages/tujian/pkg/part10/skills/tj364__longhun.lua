-- General: 神赵云 (tj364__shenzhaoyun) / Skill: 龙魂 (tj364__longhun)
-- adapted from tenyear_mini/pkg/tenyear_mini_shzl/skills/longhun.lua (GPL-3.0)
local tj364__longhun = fk.CreateSkill {
  name = "tj364__longhun",
}

Fk:loadTranslationTable{
  ["tj364__longhun"] = "龙魂",
  [":tj364__longhun"] = "你可以将至多两张同花色的牌按以下规则使用或打出：♥当【桃】；♦当火【杀】；♣当【闪】；♠当【无懈可击】。若你以此法使用了两张红色牌，则此牌回复值或伤害值+1。若你以此法使用或打出了两张黑色牌，则你弃置当前回合角色一张牌。（每回合限20次）",

  ["#tj364__longhun"] = "龙魂：将至多两张相同花色的牌当对应的牌使用或打出",

}

tj364__longhun:addEffect("viewas", {
  pattern = "peach,slash,jink,nullification",
  prompt = "#tj364__longhun",
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 2,
      min_num = 1,
      pattern = ".",
    }
    if card_name == "peach" then
      vs_pattern.pattern = ".|.|heart"
    elseif card_name == "fire__slash" or card_name == "slash" then
      vs_pattern.pattern = ".|.|diamond"
    elseif card_name == "jink" then
      vs_pattern.pattern = ".|.|club"
    elseif card_name == "nullification" then
      vs_pattern.pattern = ".|.|spade"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards == 0 or #cards > 2 then return end
    local suit = Fk:getCardById(cards[1]).suit
    local c
    if suit == Card.Heart then
      c = Fk:cloneCard("peach")
    elseif suit == Card.Diamond then
      c = Fk:cloneCard("fire__slash")
    elseif suit == Card.Club then
      c = Fk:cloneCard("jink")
    elseif suit == Card.Spade then
      c = Fk:cloneCard("nullification")
    else
      return nil
    end
    c.skillName = tj364__longhun.name
    c:addSubcards(cards)
    return c
  end,
  before_use = function(self, player, use)
    local num = #use.card.subcards
    if num == 2 then
      local suit = Fk:getCardById(use.card.subcards[1]).suit
      if suit == Card.Diamond then
        use.additionalDamage = (use.additionalDamage or 0) + 1
      elseif suit == Card.Heart then
        use.additionalRecover = (use.additionalRecover or 0) + 1
      end
    end
  end,
  after_use = function (self, player, use)
    local room = player.room
    if #use.card.subcards == 2 and Fk:getCardById(use.card.subcards[1]).color == Card.Black and
      not player.dead and not room.current.dead and not room.current:isNude() then
      room:doIndicate(player, { room.current })
      -- 牌面：弃置当前回合角色一张牌（十周年小程序版是获得）。当前回合角色是自己时只能弃可弃置的牌
      local card = room:askToChooseCard(player, {
        target = room.current,
        flag = "he",
        skill_name = tj364__longhun.name,
      })
      if card and not (room.current == player and player:prohibitDiscard(card)) then
        room:throwCard(card, tj364__longhun.name, room.current, player)
      end
    end
  end,
  -- （每回合限20次）
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(tj364__longhun.name, Player.HistoryTurn) < 20
  end,
  enabled_at_response = function(self, player, response)
    return player:usedSkillTimes(tj364__longhun.name, Player.HistoryTurn) < 20
  end,
  enabled_at_nullification = function (self, player, data)
    if player:usedSkillTimes(tj364__longhun.name, Player.HistoryTurn) >= 20 then return false end
    return #player:getHandlyIds() > 0 or
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id).suit == Card.Spade
      end) ~= nil
  end,
})

-- AI：出牌阶段（及被要求使用【杀】时）把♥当【桃】、♦当火【杀】。闪/桃/无懈的询问 AI 只用真牌，不走这里。
-- 两张同花色只在额外回复/伤害值回本时才用（每张牌按约 30 收益计代价）。
tj364__longhun:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local by_suit = {}
    for _, id in ipairs(ai:getEnabledCards()) do
      local suit = Fk:getCardById(id).suit
      if suit == Card.Heart or suit == Card.Diamond then
        by_suit[suit] = by_suit[suit] or {}
        table.insert(by_suit[suit], id)
      end
    end
    local best, best_val = nil, 0
    for suit, ids in pairs(by_suit) do
      ai:sortCards(ids, "keep_value")
      for n = 1, math.min(2, #ids) do
        local subs = table.slice(ids, 1, n + 1)
        for _, id in ipairs(subs) do ai:selectCard(id, true) end
        local card = ai:getSelectedCard()
        if card and #ai:getSelectedCards() == n then
          local cost = 0
          for _, id in ipairs(subs) do cost = cost + 30 + ai:getCardValue(id, "keep_value") / 10 end
          for targets in self:searchTargetSelections(ai) do
            local tos = targets
            if #tos == 0 and card.name == "peach" then tos = { ai.player } end
            if #tos > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = ai.player, tos = tos, card = card }
              end)
              if n == 2 then -- 两张红牌：回复值或伤害值 +1（杀可能被闪，按一半计）
                v = v + ai:getBenefitOfEvents(function(logic)
                  if suit == Card.Heart then
                    logic:recover { who = tos[1], num = 1, recoverBy = ai.player, skillName = self.skill_name }
                  else
                    logic:damage { from = ai.player, to = tos[1], damage = 1, damageType = fk.FireDamage,
                      skillName = self.skill_name }
                  end
                end) / (suit == Card.Heart and 1 or 2)
              end
              v = v - cost
              if v > best_val then best, best_val = { subs, targets }, v end
            end
          end
          ai:unSelectAllTargets()
        end
        for i = #subs, 1, -1 do ai:selectCard(subs[i], false) end
      end
    end
    return best, best_val
  end,
})

return tj364__longhun
