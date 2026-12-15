-- General: tj180__zhugejun (诸葛均)  Skill: 耕读
-- adapted from tenyear/pkg/tenyear_huicui/skills/gengdu.lua

local tj180__gengdu = fk.CreateSkill {
  name = "tj180__gengdu",
}

Fk:loadTranslationTable{
  ["tj180__gengdu"] = "耕读",
  [":tj180__gengdu"] = "出牌阶段开始时，你可以亮出牌堆顶四张牌，并选择一种颜色的牌获得：黑色牌，然后本阶段限X次，当你使用黑色牌后，你摸两张牌，本回合这些牌无法使用或打出且不计入手牌上限；红色牌，然后本阶段限X次，你可以将一张红色牌当作一张本回合未使用过的普通锦囊牌使用（X为你本次未以此法获得的牌数）。",

  ["#tj180__gengdu-ask"] = "耕读：获得一种颜色的牌，根据颜色和未获得的张数本阶段执行效果",
  ["@tj180__gengdu-phase"] = "耕读",
  ["#tj180__gengdu"] = "耕读：将一张红色牌当一张本回合未使用过的普通锦囊牌使用",
  ["@@tj180__gengdu-inhand-turn"] = "耕读",
}

tj180__gengdu:addEffect("viewas", {
  pattern = ".|.|.|.|.|trick",
  prompt = "#tj180__gengdu",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red",
  },
  interaction_helper = function(self, player, selected_cards)
    local all_names = Fk:getAllCardNames("t")
    local names = player:getViewAsCardNames(tj180__gengdu.name, all_names, selected_cards, player:getTableMark("tj180__gengdu-turn"))
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return nil end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj180__gengdu.name, cards)
  end,
  before_use = function(self, player, use)
    local mark = player:getTableMark("@tj180__gengdu-phase")
    mark[2] = mark[2] - 1
    player.room:setPlayerMark(player, "@tj180__gengdu-phase", mark[2] > 0 and mark or 0)
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@tj180__gengdu-phase") ~= 0 and
      player:getMark("@tj180__gengdu-phase")[1] == "red" and player:getMark("@tj180__gengdu-phase")[2] > 0 and
      #player:getViewAsCardNames(tj180__gengdu.name, Fk:getAllCardNames("t"), nil, player:getTableMark("tj180__gengdu-turn")) > 0
  end,
  enabled_at_response = Util.FalseFunc,
  enabled_at_nullification = Util.FalseFunc,
})

tj180__gengdu:addAcquireEffect(function(self, player, is_start)
  if not is_start and player.room.current == player then
    local room = player.room
    local names = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if use.from == player and use.card:isCommonTrick() then
        table.insertIfNeed(names, use.card.name)
      end
    end, Player.HistoryTurn)
    if #names > 0 then
      room:setPlayerMark(player, "tj180__gengdu-turn", names)
    end
  end
end)

tj180__gengdu:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@tj180__gengdu-phase") ~= 0 and player:getMark("@tj180__gengdu-phase")[1] == "red" and
      data.card:isCommonTrick()
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMark(player, "tj180__gengdu-turn", data.card.name)
  end,
})

tj180__gengdu:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj180__gengdu.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cids = room:getNCards(4)
    room:turnOverCardsFromDrawPile(player, cids, tj180__gengdu.name)
    room:delay(2000)

    local cards, choices = {}, {}
    for _, id in ipairs(cids) do
      local card = Fk:getCardById(id)
      local cardType = card:getColorString()
      if not cards[cardType] then
        table.insert(choices, cardType)
      end
      cards[cardType] = cards[cardType] or {}
      table.insert(cards[cardType], id)
    end
    if #choices == 1 then
      local existingColor = choices[1]   
      if existingColor == "red" then
        table.insert(choices, "black")
      elseif existingColor == "black" then
        table.insert(choices, "red")
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj180__gengdu.name,
      prompt = "#tj180__gengdu-ask",
    })
    if cards[choice] then  -- fix: 选了不存在的颜色则不获得牌（X=4）
      room:obtainCard(player, cards[choice], true, fk.ReasonJustMove, player, tj180__gengdu.name)
    end
    local num=4
      if cards[choice] then
        num=4 - #cards[choice]
      end
    if not player.dead then
      room:setPlayerMark(player, "@tj180__gengdu-phase", {choice, num})
    end
    room:cleanProcessingArea(cids)
  end,
})

tj180__gengdu:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card.color == Card.Black and player:getMark("@tj180__gengdu-phase") ~= 0 and
      player:getMark("@tj180__gengdu-phase")[1] == "black" and player:getMark("@tj180__gengdu-phase")[2] > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("@tj180__gengdu-phase")
    mark[2] = mark[2] - 1
    room:setPlayerMark(player, "@tj180__gengdu-phase", mark[2] > 0 and mark or 0)
    player:drawCards(2, tj180__gengdu.name, nil, "@@tj180__gengdu-inhand-turn")
  end,
})

tj180__gengdu:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local subcards = card:isVirtual() and card.subcards or {card.id}
    return #subcards > 0 and table.find(subcards, function(id)
      return Fk:getCardById(id):getMark("@@tj180__gengdu-inhand-turn") > 0
    end)
  end,
  prohibit_response = function(self, player, card)
    local subcards = card:isVirtual() and card.subcards or {card.id}
    return #subcards > 0 and table.find(subcards, function(id)
      return Fk:getCardById(id):getMark("@@tj180__gengdu-inhand-turn") > 0
    end)
  end,
})
tj180__gengdu:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@tj180__gengdu-inhand-turn") > 0
  end,
})

tj180__gengdu:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 选颜色：亮出的牌里哪种多拿哪种；一样多时手里黑牌多就拿黑（摸牌），否则拿红（转锦囊）
tj180__gengdu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local cnt = { red = 0, black = 0 }
    for _, id in ipairs(ai.room.processing_area or {}) do
      local c = Fk:getCardById(id):getColorString()
      if cnt[c] then cnt[c] = cnt[c] + 1 end
    end
    local blackHand = #table.filter(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id).color == Card.Black end)
    local pick = "red"
    if cnt.black > cnt.red or (cnt.black == cnt.red and blackHand >= 2) then pick = "black" end
    if not table.contains(choices, pick) then pick = choices[1] end
    return { pick }, 1
  end,
})
-- 红牌当锦囊：最便宜的红牌，逐个牌名/目标算收益
tj180__gengdu:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 4,
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).color == Card.Red end)
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local cost = ai:getCardValue(id, "keep_value") / 10
    local names = player:getViewAsCardNames(self.skill_name, Fk:getAllCardNames("t"), { id }, player:getTableMark("tj180__gengdu-turn"))
    local best, best_val = nil, 0
    for _, name in ipairs(names) do
      local card = Fk:cloneCard(name, nil, nil, self.skill_name, { id })
      if player:canUse(card) and name ~= "collateral" then
        if card.skill:getMinTargetNum(player) == 0 then
          local tos = table.filter(ai.room.alive_players, function(p) return player:canUseTo(card, p) end)
          if #tos > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = tos, card = card }
            end) - cost
            if v > best_val then best, best_val = { { id }, {}, name }, v end
          end
        else
          for _, p in ipairs(ai.room.alive_players) do
            if p ~= player and player:canUseTo(card, p) then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = { p }, card = card }
              end) - cost
              if v > best_val then best, best_val = { { id }, { p }, name }, v end
            end
          end
        end
      end
    end
    return best, best_val
  end,
})

return tj180__gengdu
