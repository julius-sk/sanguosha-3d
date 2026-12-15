-- General: 谋甘宁 (tj184__mouganning) / Skill: 锦铃
-- 原创实现；连招的记录方式同霸关（tj271__baguan）。判断：
--   * 连招：你使用一张装备牌后，紧接着使用的下一张牌是黑色牌，此牌结算后你可以发动；
--   * 「将一张牌当【过河拆桥】使用」：手牌或装备区的牌；
--   * 花色比较用【过河拆桥】（即转化用的那张牌）的花色和被弃置的牌的花色；
--     一致：对被弃牌的角色造成1点雷电伤害并随机废除其一个装备栏；
--     不一致：你从弃牌堆获得被弃置的牌并回复1点体力。
local jinling = fk.CreateSkill {
  name = "tj184__jinling",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj184__jinling"] = "锦铃",
  [":tj184__jinling"] = "连招技 （装备牌+黑色牌）你将一张牌当【过河拆桥】使用，若即将弃置的牌与你的【过河拆桥】花色一致，你对其造成一点雷电伤害并随机废除其一个装备栏；花色不一致，你获得此弃置的牌并回复一点体力。",

  ["@@tj184__jinling"] = "锦铃 +黑色牌",
  ["#tj184__jinling-use"] = "锦铃：你可以将一张牌当【过河拆桥】使用",
}

jinling:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(jinling.name, true) and
      not table.contains(data.card.skillNames, jinling.name)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj184__jinling") > 0 and data.card.color == Card.Black then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[jinling.name] = true
    end
    room:setPlayerMark(player, "@@tj184__jinling", data.card.type == Card.TypeEquip and 1 or 0)
  end,
})

jinling:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jinling.name) and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[jinling.name] and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askToUseVirtualCard(player, {
      name = "dismantlement",
      skill_name = jinling.name,
      prompt = "#tj184__jinling-use",
      cancelable = true,
      card_filter = { n = 1 },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

-- 【过河拆桥】弃牌后的结算
jinling:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
    if not e or e.data.from ~= player or not table.contains(e.data.card.skillNames, jinling.name) then return false end
    for _, move in ipairs(data) do
      if move.moveReason == fk.ReasonDiscard and move.proposer == player and move.from and move.from ~= player then
        return true
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local e = room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
    local suit = e.data.card.suit
    for _, move in ipairs(data) do
      if move.moveReason == fk.ReasonDiscard and move.proposer == player and move.from and move.from ~= player then
        local victim = move.from
        for _, info in ipairs(move.moveInfo) do
          if player.dead then return end
          local c = Fk:getCardById(info.cardId)
          if c.suit == suit and suit ~= Card.NoSuit then
            if not victim.dead then
              room:damage{ from = player, to = victim, damage = 1, damageType = fk.ThunderDamage, skillName = jinling.name }
            end
            if not victim.dead and #victim:getAvailableEquipSlots() > 0 then
              room:abortPlayerArea(victim, table.random(victim:getAvailableEquipSlots()))
            end
          else
            if room:getCardArea(info.cardId) == Card.DiscardPile then
              room:obtainCard(player, info.cardId, true, fk.ReasonJustMove, player, jinling.name)
            end
            if not player.dead and player:isWounded() then
              room:recover{ who = player, num = 1, recoverBy = player, skillName = jinling.name }
            end
          end
        end
      end
    end
  end,
})

-- AI：连招成立时，用最不值钱的牌当【过河拆桥】拆牌最多的敌人
jinling:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return nil end
    ai:selectCard(cards[1], true)
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("hej") > n then best, n = p, #p:getCardIds("hej") end
    end
    ai:selectCard(cards[1], false)
    if not best then return nil end
    return { { cards[1] }, { best } }, 1
  end,
})

jinling:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@@tj184__jinling", 0)
end)

return jinling
