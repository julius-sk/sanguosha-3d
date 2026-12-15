-- General: 谋张任 (tj294__mouzhangren) / Skill: 慑道 (tj294__shedao)
-- adapted from tenyear/pkg/tenyear_mou/skills/shedao.lua (FreeKill community package, GPL-3.0)
local tj294__shedao = fk.CreateSkill {
  name = "tj294__shedao",
}

Fk:loadTranslationTable{
  ["tj294__shedao"] = "慑道",
  [":tj294__shedao"] = "你的回合内，其他角色的牌进入弃牌堆时，你可以选择一项：1.获得其中任意张红色牌并弃置一张黑色牌，然后本回合这些牌不计入手牌上限；2.获得其中的【杀】并永久视为雷【杀】。",

  ["#tj294__shedao-choice"] = "慑道：你可以选择一项发动",
  ["tj294__shedao_red"] = "获得其中任意张红色牌并弃置一张黑色牌",
  ["tj294__shedao_slash"] = "获得其中的【杀】并永久视为雷【杀】",
  ["#tj294__shedao-cards"] = "慑道：获得其中任意张红色牌并弃置一张黑色牌",
  ["@@tj294__shedao-inhand-turn"] = "慑道",

}

local shedaoCardFilter = function(room, id)
  if table.contains(room.discard_pile, id) then
    local card = Fk:getCardById(id)
    return card.trueName == "slash" or card.color == Card.Red
  end
  return false
end

tj294__shedao:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    local room = player.room
    if player:hasSkill(tj294__shedao.name) and room.current == player then
      local cards, toUseOrResponse, toPindian, toConfirm = {}, {}, {}, {}
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          if move.from and move.from ~= player then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                shedaoCardFilter(room, info.cardId) then
                table.insert(cards, info.cardId)
              end
            end
          else
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.Processing and shedaoCardFilter(room, info.cardId) then
                if move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonResponse then
                  table.insert(toUseOrResponse, info.cardId)
                elseif move.moveReason == fk.ReasonPindian then
                  table.insert(toPindian, info.cardId)
                else
                  table.insert(toConfirm, info.cardId)
                end
              end
            end
          end
        end
      end
      if #toUseOrResponse > 0 then
        local move_event = room.logic:getCurrentEvent()
        local parent_event = move_event.parent
        if parent_event.event == GameEvent.UseCard or parent_event.event == GameEvent.RespondCard then
          local use = parent_event.data ---@type UseCardData|RespondCardData
          if use.from ~= player and use.subcardsFromInfo then
            for _, info in ipairs(use.subcardsFromInfo) do
              if table.removeOne(toUseOrResponse, info.cardId) and info.from == use.from then
                --使用木马里的牌也能发动，故不判fromArea
                table.insert(cards, info.cardId)
              end
            end
          end
        end
      end
      if #toPindian > 0 then
        local move_event = room.logic:getCurrentEvent()
        local parent_event = move_event.parent
        if parent_event.event == GameEvent.Pindian then
          local pindian = parent_event.data ---@type PindianData
          if pindian.from ~= player then
            for _, id in ipairs(room:getSubcardsByRule(pindian.fromCard)) do
              if table.removeOne(toPindian, id) then
                table.insert(cards, id)
              end
            end
          end
          for to, result in pairs(pindian.results) do
            if to ~= player then
              for _, id in ipairs(room:getSubcardsByRule(result.toCard)) do
                if table.removeOne(toPindian, id) then
                  table.insert(cards, id)
                end
              end
            end
          end
        end
      end
      if #toConfirm > 0 then
        local start_id = room.logic:getCurrentEvent().id
        room.logic:getEventsByRule(GameEvent.MoveCards, 1, function(e)
          if e.id < start_id then
            for _, move in ipairs(e.data) do
              for _, info in ipairs(move.moveInfo) do
                if table.removeOne(toConfirm, info.cardId) and move.from ~= player and
                  (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
                  table.insert(cards, info.cardId)
                end
              end
            end
            return (#toConfirm == 0)
          end
        end, 0)
      end
      if #cards > 0 then
        event:setCostData(self, { cards = cards })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local all_choice = {"tj294__shedao_red", "tj294__shedao_slash", "Cancel"}
    local reds, slashs = {}, {}
    for _, id in ipairs(event:getCostData(self).cards) do
      local card = Fk:getCardById(id)
      if card.color == Card.Red then
        table.insert(reds, id)
      end
      if card.trueName == "slash" then
        table.insert(slashs, id)
      end
    end
    local choices = {"Cancel"}
    if #reds > 0 and table.find(player:getCardIds("he"), function(id)
      local card = Fk:getCardById(id)
      return card.color == Card.Black and not player:prohibitDiscard(card)
    end) ~= nil then
      table.insert(choices, "tj294__shedao_red")
    end
    if #slashs > 0 then
      table.insert(choices, "tj294__shedao_slash")
    end
    local choice = player.room:askToChoice(player, {
      choices = choices,
      skill_name = tj294__shedao.name,
      prompt = "#tj294__shedao-choice",
      all_choices = all_choice
    })
    if choice == "tj294__shedao_red" then
      event:setCostData(self, { cards = reds, choice = choice })
      return true
    elseif choice == "tj294__shedao_slash" then
      event:setCostData(self, { cards = slashs, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skillName = tj294__shedao.name
    local dat = event:getCostData(self)
    local cards = dat.cards ---@type integer[]
    if dat.choice == "tj294__shedao_red" then
      if not table.find(player:getCardIds("he"), function(id)
        local card = Fk:getCardById(id)
        return card.color == Card.Black and not player:prohibitDiscard(card)
      end) then
        return
      end
      cards = room:askToCards(player, {
        min_num = 1,
        max_num = #cards,
        include_equip = false,
        skill_name = skillName,
        pattern = tostring(Exppattern{ id = cards }),
        prompt = "#tj294__shedao-cards",
        cancelable = false,
        expand_pile = cards
      })
      room:obtainCard(player, cards, true, fk.ReasonJustMove, player, skillName)
      if player.dead then return end
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = skillName,
        pattern = ".|.|black",
        cancelable = false,
      })
      if player.dead then return end
      for _, id in ipairs(player:getCardIds("h")) do
        if table.contains(cards, id) then
          room:setCardMark(Fk:getCardById(id), "@@tj294__shedao-inhand-turn", 1)
        end
      end
    elseif dat.choice == "tj294__shedao_slash" then
      room:obtainCard(player, cards, true, fk.ReasonJustMove, player, skillName)
      for _, id in ipairs(player:getCardIds("h")) do
        if table.contains(cards, id) then
          room:setCardMark(Fk:getCardById(id), "tj294__shedao_slash", 1)
          Fk:filterCard(id, player)
        end
      end
    end
  end,
})

--在所有角色的手牌区时视为雷【杀】
tj294__shedao:addEffect("filter", {
  card_filter = function(self, to_select, player)
    return to_select:getMark("tj294__shedao_slash") ~= 0 and table.contains(player:getCardIds("h"), to_select.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("thunder__slash", card.suit, card.number)
  end,
})

tj294__shedao:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@tj294__shedao-inhand-turn") > 0
  end,
})

-- AI: 有【杀】就拿【杀】（变雷杀，配合迅矢）；否则拿红牌（弃一张最不值钱的黑牌）
tj294__shedao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj294__shedao_slash") then return { "tj294__shedao_slash" }, 1 end
    if table.contains(choices, "tj294__shedao_red") then return { "tj294__shedao_red" }, 1 end
    return { "Cancel" }, 0
  end,
})
-- 红牌全拿
tj294__shedao:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    return table.slice(cards, 1, math.min(#cards, data.num) + 1), 1
  end,
})
tj294__shedao:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 0
  end,
})

return tj294__shedao
