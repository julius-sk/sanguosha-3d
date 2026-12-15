
local shelie = fk.CreateSkill {
  name = "ofl2__shelie",
}

Fk:loadTranslationTable{
  ["ofl2__shelie"] = "涉猎",
  [":ofl2__shelie"] = "摸牌阶段，你可以改为展示牌堆顶的五张牌，然后获得其中每种花色的牌各一张，"..
  "若如此做，本回合〖攻心〗改为出牌阶段限5-X次（X为你获得的牌数）；"..
  "若一名角色于你回合内展示过基本牌或普通锦囊牌，本回合你可以将一张花色相同的牌当此牌使用。",

  ["#ofl2__shelie"] = "涉猎：你可以将对应花色的牌当本回合展示过的牌使用",
}

shelie:addEffect("viewas", {
  pattern = ".",
  prompt = "#ofl2__shelie",
  handly_pile = true,
  interaction = function(self, player)
    local all_names = {}
    for k, _ in pairs(player:getTableMark("ofl2__shelie-turn")) do
      if Fk:cloneCard(k).type == Card.TypeBasic then
        table.insert(all_names, k)
      end
    end
    for k, _ in pairs(player:getTableMark("ofl2__shelie-turn")) do
      if Fk:cloneCard(k):isCommonTrick() then
        table.insert(all_names, k)
      end
    end
    local names = player:getViewAsCardNames(shelie.name, all_names)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected ==  0 and
      table.contains(player:getTableMark("ofl2__shelie-turn")[self.interaction.data] or {}, Fk:getCardById(to_select).suit)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = shelie.name
    card:addSubcards(cards)
    return card
  end,
  enabled_at_play = function (self, player)
    return player:getMark("ofl2__shelie-turn") ~= 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:getMark("ofl2__shelie-turn") ~= 0
  end,
  enabled_at_nullification = function (self, player, data)
    return player:getTableMark("ofl2__shelie-turn")["nullification"] and
      (not player:isNude() or #player:getHandlyIds() > 0)
  end,
})

shelie:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shelie.name) and player.phase == Player.Draw and
      not data.phase_end
  end,
  on_use = function(self, event, target, player, data)
    data.phase_end = true
    local room = player.room
    local cards = room:getNCards(5)
    room:showCards(cards, nil, player)
    local get = {}
    for _, id in ipairs(cards) do
      local suit = Fk:getCardById(id).suit
      if table.every(get, function (id2)
        return Fk:getCardById(id2).suit ~= suit
      end) then
        table.insert(get, id)
      end
    end
    get = room:askToArrangeCards(player, {
      skill_name = shelie.name,
      card_map = cards,
      prompt = "#shelie-choose",
      free_arrange = false,
      box_size = 0,
      max_limit = { 5, 4 },
      min_limit = { 0, #get },
      poxi_type = "shelie",
      default_choice = { {}, get },
    })[2]
    if #get > 0 then
      room:setPlayerMark(player, "ofl2__gongxin-turn", 5 - #get)
      room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonJustMove, shelie.name, nil, true, player)
    end
  end,
})

shelie:addEffect(fk.CardShown, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(shelie.name, true) and
      player.room:getCurrent() == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("ofl2__shelie-turn")
    for _, id in ipairs(data.cardIds) do
      local card = Fk:getCardById(id)
      if card.type == Card.TypeBasic or card:isCommonTrick() then
        mark[card.name] = mark[card.name] or {}
        table.insertIfNeed(mark[card.name], card.suit)
      end
    end
    room:setPlayerMark(player, "ofl2__shelie-turn", mark)
  end,
})

shelie:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc
})

return shelie
