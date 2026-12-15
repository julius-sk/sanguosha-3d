-- General: tj360__zhangshiping (张世平)  Skill: tj360__zangmao (驵贸)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zangmao.lua (GPL-3.0)
local tj360__zangmao = fk.CreateSkill {
  name = "tj360__zangmao",
}

Fk:loadTranslationTable{
  ["tj360__zangmao"] = "驵贸",
  [":tj360__zangmao"] = "出牌阶段限三次，你可以选择一项：1.弃置任意张♦牌，然后从牌堆或弃牌堆随机获得等量张坐骑牌；2.交给一名其他角色一张♦牌，然后获得其装备区里的一张坐骑牌；3.将一张坐骑牌置入一名其他角色的装备区，然后其交给你两张手牌（不足则全给）。",

  ["#tj360__zangmao-invoke"] = "驵贸：你可选择一项发动",
  ["tj360__zangmao_search"] = "检索坐骑",
  ["tj360__zangmao_buy"] = "购买坐骑",
  ["tj360__zangmao_sell"] = "出售坐骑",
  ["#tj360__zangmao-search"] = "驵贸：弃置任意张<font color='red'>♦</font>牌，从牌堆或弃牌堆随机获得等量张坐骑牌",
  ["#tj360__zangmao-buy"] = "驵贸：交给一名其他角色一张<font color='red'>♦</font>牌，获得其装备区一张坐骑牌",
  ["#tj360__zangmao-sell"] = "驵贸：将一张坐骑牌置入一名其他角色装备区，其交给你两张手牌",
  ["#tj360__zangmao-give"] = "驵贸：请交给 %src 两张手牌",

}

tj360__zangmao:addEffect("active", {
  anim_type = "support",
  prompt = function(self, pplayer, selected_cards)
    if self.interaction.data then
      return "#tj360__zangmao-" .. string.sub(self.interaction.data, 9)
    end
    return "#tj360__zangmao-invoke"
  end,
  max_phase_use_time = 3,
  times = function (self, player)
    return player.phase == Player.Play and 3 - player:usedEffectTimes(tj360__zangmao.name, Player.HistoryPhase) or -1
  end,
  interaction = UI.ComboBox { choices = {"tj360__zangmao_search", "tj360__zangmao_buy", "tj360__zangmao_sell"} },
  min_card_num = 1,
  card_filter = function(self, player, to_select, selected)
    local card = Fk:getCardById(to_select)
    local choice = self.interaction.data
    if choice == "tj360__zangmao_search" then
      return card.suit == Card.Diamond and not player:prohibitDiscard(card)
    elseif choice == "tj360__zangmao_buy" then
      return #selected == 0 and card.suit == Card.Diamond
    elseif choice == "tj360__zangmao_sell" then
      return #selected == 0 and (card.sub_type == Card.SubtypeDefensiveRide or card.sub_type == Card.SubtypeOffensiveRide)
    end
  end,
  target_num = function(self, player)
    return self.interaction.data == "tj360__zangmao_search" and 0 or 1
  end,
  fix_targets = function(self, player, selected_cards, card, extra_data)
    if self.interaction.data == "tj360__zangmao_search" then return {} end
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    local choice = self.interaction.data
    if choice == "tj360__zangmao_buy" then
      return #selected == 0 and to_select ~= player
    elseif choice == "tj360__zangmao_sell" then
      return #selected == 0 and to_select ~= player and
        #selected_cards > 0 and to_select:canMoveCardIntoEquip(selected_cards[1], false)
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = self.interaction.data
    if choice == "tj360__zangmao_search" then
      local x = #effect.cards
      room:throwCard(effect.cards, tj360__zangmao.name, player, player)
      if player.dead then return end
      local cards = room:getCardsFromPileByRule(".|.|.|.|.|defensive_ride,offensive_ride", x)
      if #cards < x then
        --待测：是否同时移动
        table.insertTable(cards, room:getCardsFromPileByRule(".|.|.|.|.|defensive_ride,offensive_ride", x - #cards, "discardPile"))
      end
      if #cards > 0 then
        room:obtainCard(player, cards, false, fk.ReasonJustMove, player, tj360__zangmao.name)
      end
    elseif choice == "tj360__zangmao_buy" then
      local to = effect.tos[1]
      room:obtainCard(to, effect.cards, false, fk.ReasonGive, player, tj360__zangmao.name)
      if player.dead or to.dead then return end
      local ride_tab = {}
      for _, card in ipairs(to:getEquipCards()) do
        if card.sub_type == Card.SubtypeDefensiveRide or card.sub_type == Card.SubtypeOffensiveRide then
          table.insert(ride_tab, card:getEffectiveId())
        end
      end
      if #ride_tab == 0 then return end
      local id = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { "equip_horse", ride_tab } } },
        skill_name = tj360__zangmao.name,
      })
      room:obtainCard(player, id, true, fk.ReasonPrey, player, tj360__zangmao.name)
    elseif choice == "tj360__zangmao_sell" then
      local to = effect.tos[1]
      room:moveCardIntoEquip(to, effect.cards[1], tj360__zangmao.name, false, player)
      if player.dead or to:isKongcheng() then return end
      local cards = room:askToCards(to, {
        min_num = math.min(2, to:getHandcardNum()),
        max_num = 2,
        include_equip = false,
        skill_name = tj360__zangmao.name,
        prompt = "#tj360__zangmao-give:"..player.id,
        cancelable = false,
      })
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, tj360__zangmao.name, nil, false, to)
    end
  end,
})

-- AI (play phase), best first:
--   sell: put a horse into an enemy's empty slot, they hand me 2 cards;
--   search: with no horse in hand and such an enemy around, swap my cheapest ♦ hand card for a horse;
--   buy: give my cheapest ♦ hand card to an enemy for its equipped horse.
-- Never pays with a peach.
local function isRide(id)
  local t = Fk:getCardById(id).sub_type
  return t == Card.SubtypeDefensiveRide or t == Card.SubtypeOffensiveRide
end
local function cheapDiamond(ai)
  local ids = table.filter(ai.player:getCardIds("h"), function(id)
    local c = Fk:getCardById(id)
    return c.suit == Card.Diamond and c.trueName ~= "peach"
  end)
  ai:sortCards(ids, "keep_value")
  return ids[1]
end
local function sellTarget(ai, horse)
  local best
  for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
    if ai:isEnemy(p) and p:getHandcardNum() >= 2 and (horse == nil or p:canMoveCardIntoEquip(horse, false)) and
      (best == nil or p:getHandcardNum() > best:getHandcardNum()) then
      best = p
    end
  end
  return best
end
tj360__zangmao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local horses = table.filter(player:getCardIds("h"), isRide)
    table.insertTable(horses, table.filter(player:getCardIds("e"), isRide))
    for _, horse in ipairs(horses) do
      local to = sellTarget(ai, horse)
      if to then return { { horse }, { to }, "tj360__zangmao_sell" }, 80 end
    end
    local dia = cheapDiamond(ai)
    if not dia then return nil end
    if not table.find(player:getCardIds("h"), isRide) and sellTarget(ai, nil) then
      return { { dia }, {}, "tj360__zangmao_search" }, 30
    end
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isEnemy(p) and table.find(p:getCardIds("e"), isRide) then
        return { { dia }, { p }, "tj360__zangmao_buy" }, 20
      end
    end
  end,
})
-- the buyer of my horse: hand over the cheapest cards
tj360__zangmao:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, (data.min_num or 1) + 1), 1
  end,
})

return tj360__zangmao
