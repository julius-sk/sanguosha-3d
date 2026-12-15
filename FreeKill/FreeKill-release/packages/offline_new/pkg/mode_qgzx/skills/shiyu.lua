
local shiyu = fk.CreateSkill{
  name = "ofl_qg__shiyu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__shiyu"] = "施狱",
  [":ofl_qg__shiyu"] = "锁定技，摸牌阶段，你放弃摸牌，改为亮出牌堆顶的牌直到亮出牌包含四种花色，然后你选择每种花色各一张牌获得之。",

  ["#ofl_qg__shiyu-prey"] = "施狱：获得不同花色的牌各一张",
}

Fk:addPoxiMethod{
  name = shiyu.name,
  card_filter = function(to_select, selected, data)
    ---@cast data integer[][]
    if table.contains(data[2], to_select) then return true end
    local suit = Fk:getCardById(to_select).suit
    return table.every(data[2], function (id)
      return Fk:getCardById(id).suit ~= suit
    end)
  end,
  feasible = Util.TrueFunc,
}

shiyu:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiyu.name) and player.phase == Player.Draw and
      not data.phase_end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.phase_end = true
    local cards, suits = {}, {}
    while #suits < 4 do
      local card = room:getNCards(1)
      room:turnOverCardsFromDrawPile(player, card, shiyu.name)
      table.insert(cards, card[1])
      if Fk:getCardById(card[1]).suit ~= Card.NoSuit then
        table.insertIfNeed(suits, Fk:getCardById(card[1]).suit)
      end
      room:delay(200)
    end
    local get = {}
    for _, id in ipairs(cards) do
      local suit = Fk:getCardById(id).suit
      if suit ~= Card.NoSuit and
        table.every(get, function (id2)
          return Fk:getCardById(id2).suit ~= suit
        end) then
        table.insert(get, id)
      end
    end
    get = room:askToArrangeCards(player, {
      skill_name = shiyu.name,
      card_map = cards,
      prompt = "#ofl_qg__shiyu-prey",
      free_arrange = false,
      box_size = 0,
      max_limit = { #cards, 4 },
      min_limit = { 0, #get },
      poxi_type = shiyu.name,
      default_choice = { {}, get },
    })[2]
    if #get > 0 then
      room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonJustMove, shiyu.name, nil, true, player)
    end
    room:cleanProcessingArea(cards)
  end,
})

return shiyu
