-- General: tj101__mouzhugeliang (谋诸葛亮)  Skill: 孤熠
-- adapted from tenyear/pkg/tenyear_mou/skills/guyi.lua (FreeKill community package, GPL-3.0)

local tj101__guyi = fk.CreateSkill {
  name = "tj101__guyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj101__guyi"] = "孤熠",
  [":tj101__guyi"] = "锁定技，每回合限三次，当“熠”离开你的手牌区后，你观看牌堆顶X张牌选择其中一张牌获得并标记为“熠”，然后以任意顺序放回牌堆顶（X为本轮触发此效果的次数且至多为7），每回合开始时，若你手牌中没有“熠”，你摸一张牌并选择一张牌标记为“熠”。",

  ["@@tj101__guyi-inhand"] = "熠",
  ["#tj101__guyi-ask"] = "孤熠：选择一张手牌标记为“熠”",
  ["#tj101__guyi-arrange"] = "孤熠：选择其中一张获得作为“熠”，将其余牌以任意顺序置于牌堆顶",

}

tj101__guyi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(tj101__guyi.name) and player:usedEffectTimes(self.name, Player.HistoryTurn) < 3 then
      return table.find(data, function(move)
        if move.from == player then
          return table.find(move.moveInfo, function(info)
            return info.fromArea == Card.PlayerHand and info.beforeCard:getMark("@@tj101__guyi-inhand") > 0
          end) ~= nil
        end
      end)
    end
  end,
  on_use = function (self, event, target, player, data)
    ---@type string
    local skillName = tj101__guyi.name
    local room = player.room
    local numTriggered = 0

    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and info.beforeCard:getMark("@@tj101__guyi-inhand") > 0 then
            numTriggered = numTriggered + 1
            if numTriggered > 1 then
              player:addSkillUseHistory(self.name)
            end

            local x = math.min(player:usedEffectTimes(self.name, Player.HistoryRound), 7)
            local toView = room:getNCards(x)
            room:turnOverCardsFromDrawPile(player, toView, skillName, false)
            local ret = room:askToArrangeCards(
              player,
              {
                card_map = { toView, "Top", "toObtain" },
                free_arrange = true,
                max_limit = { x, 1 },
                min_limit = { 0, 1 },
                skill_name = skillName,
                prompt = "#tj101__guyi-arrange",
              }
            )

            local top, toObtain = ret[1], ret[2]
            room:returnCardsToDrawPile(player, top, skillName, "top", false)
            if not player:isAlive() then
              return false
            end

            if room:getCardArea(toObtain[1]) == Card.Processing then
              room:obtainCard(player, toObtain, false, fk.ReasonPrey, player, skillName, "@@tj101__guyi-inhand")
            end
          end

          if not player:isAlive() then
            return false
          end
        end
      end
    end
  end,
})

tj101__guyi:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj101__guyi.name) and
      not table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id):getMark("@@tj101__guyi-inhand") > 0
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:drawCards(1, tj101__guyi.name)
    if not player:isKongcheng() then
      local cards = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        skill_name = tj101__guyi.name,
        include_equip = false,
        prompt = "#tj101__guyi-ask",
        cancelable = false,
      })
      room:setCardMark(Fk:getCardById(cards[1], true), "@@tj101__guyi-inhand", 1)
    end
  end,
})

-- 锁定技内部选择：把最可能先用掉/弃掉的牌标记为“熠”（keep_value 最低）
tj101__guyi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj101__guyi
