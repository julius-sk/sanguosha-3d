
local fanjian = fk.CreateSkill {
  name = "mini_mou__fanjian",
}

Fk:loadTranslationTable{
  ["mini_mou__fanjian"] = "反间",
  [":mini_mou__fanjian"] = "出牌阶段限一次，若你有手牌，你可以摸一张牌，然后选择两张手牌展示之（须包含你本次摸到的牌）并选择一名其他角色，"..
  "令其获得其中一张牌。若其选择的牌不是你本次摸的牌，其失去1点体力。",

  ["#mini_mou__fanjian"] = "反间：你可以摸一张牌，然后展示两张手牌，令一名角色获得其中一张",
  ["#mini_mou__fanjian-choose"] = "反间：展示两张手牌（须包含摸到的牌），令一名角色获得其中一张",
  ["#mini_mou__fanjian-prey"] = "反间：获得其中一张牌，若不为 %src 摸到的牌则你失去1点体力",

  ["$mini_mou__fanjian1"] = "若不念汝三世之功，今日定斩不赦！",
  ["$mini_mou__fanjian2"] = "比之自内，不自失也！",
}

fanjian:addAuxActiveSkill("#mini_mou__fanjian_active", {
  card_num = 2,
  target_num = 1,
  card_filter =function (self, player, to_select, selected)
    return #selected < 2 and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  feasible = function (self, player, selected, selected_cards, card)
    return #selected == 1 and #selected_cards == 2 and
      table.find(selected_cards, function (id)
        return table.contains(self.cards, id)
      end)
  end,
})

fanjian:addEffect("active", {
  anim_type = "control",
  prompt = "#mini_mou__fanjian",
  times = function (self, player)
    return player.phase == Player.Play and
      1 + player:getMark("mini_mou__yingzi-turn") - player:usedSkillTimes(fanjian.name, Player.HistoryPhase) or -1
  end,
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    return not player:isKongcheng() and
      player:usedSkillTimes(fanjian.name, Player.HistoryPhase) < 1 + player:getMark("mini_mou__yingzi-turn")
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = player:drawCards(1, fanjian.name)
    cards = table.filter(cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #cards == 0 or player:getHandcardNum() < 2 or #room:getOtherPlayers(player, false) == 0 then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini_mou__fanjian_active",
      prompt = "#mini_mou__fanjian-choose",
      cancelable = false,
      extra_data = {
        cards = cards,
      },
    })
    if not (success and dat) then
      dat = {}
      dat.targets = { room:getOtherPlayers(player, false)[1] }
      dat.cards = { cards[1] }
      local all_cards = player:getCardIds("h")
      table.removeOne(all_cards, dat.cards[1])
      table.insert(dat.cards, all_cards[1])
    end
    local all_cards = dat.cards
    player:showCards(all_cards)
    all_cards = table.filter(all_cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    local target = dat.targets[1]
    if #all_cards ~= 2 or target.dead then return end
    local id = room:askToChooseCard(target, {
      target = player,
      flag = { card_data = { { fanjian.name, all_cards } } },
      skill_name = fanjian.name,
      prompt = "#mini_mou__fanjian-prey:"..player.id,
    })
    room:moveCardTo(id, Card.PlayerHand, target, fk.ReasonPrey, fanjian.name, nil, false, target)
    if not table.contains(cards, id) and not target.dead then
      room:loseHp(target, 1, fanjian.name, player)
    end
  end,
})

return fanjian
