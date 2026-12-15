
local zhuhun = fk.CreateSkill {
  name = "zhuhun",
}

Fk:loadTranslationTable{
  ["zhuhun"] = "著魂",
  [":zhuhun"] = "游戏开始时，你随机亮出四张未加入游戏的武将牌，确认后洗混扣置（仅对你可见），"..
  "然后你摸等量的牌并在每张扣置的武将牌上正面放置一张手牌，称为“魂”。",

  ["#zhuhun_generals"] = "%from 亮出了武将 %arg",
  ["#zhuhun-ask"] = "著魂：为这些武将各放置一张牌，其他玩家可以根据牌猜测对应武将",
}

zhuhun:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhuhun.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local generals = room:getNGenerals(4)
    room:sendLog{
      type = "#zhuhun_generals",
      from = player.id,
      arg = table.concat(table.map(generals, function (g)
        return Fk:translate(g)
      end), ","),
      toast = true,
    }
    player:drawCards(#generals, zhuhun.name)
    if player:isKongcheng() then return end
    local cards, results = player:getCardIds("h"), {}
    for _ = 1, math.min(player:getHandcardNum(), #generals) do
      local success, dat = room:askToUseActiveSkill(player, {
        skill_name = "#zhuhun_active",
        prompt = "#zhuhun-ask",
        cancelable = false,
        extra_data = {
          cards = cards,
          generals = generals,
        }
      })
      if not (success and dat) then
        dat = {}
        dat.cards = { cards[1] }
        dat.interaction = generals[1]
      end
      table.removeOne(cards, dat.cards[1])
      table.removeOne(generals, dat.interaction)
      local card = Fk:getCardById(dat.cards[1])
      room:setCardMark(card, zhuhun.name, dat.interaction)
      room:setCardMark(card, "zhuhun_shown", 1)
      table.insert(results, dat.cards[1])
    end
    for _, id in ipairs(results) do
      room:setCardMark(Fk:getCardById(id), "zhuhun_shown", 0)
    end
    player:addToPile(zhuhun.name, results, true, zhuhun.name, player)
    for _, id in ipairs(results) do
      if not table.contains(player:getPile(zhuhun.name), id) then
        room:setCardMark(Fk:getCardById(id), zhuhun.name, 0)
      end
    end
  end,
})

zhuhun:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromSpecialName == zhuhun.name then
            return true
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromSpecialName == zhuhun.name and
            not table.contains(player:getPile(zhuhun.name), info.cardId) then
            local card = Fk:getCardById(info.cardId)
            room:setCardMark(card, "zhuhun_shown", 0)
            if card:getMark(zhuhun.name) ~= 0 then
              room:returnToGeneralPile({ card:getMark(zhuhun.name) })
              room:setCardMark(card, zhuhun.name, 0)
            end
          end
        end
      end
    end
  end,
})

zhuhun:addEffect("filter", {
  card_pic_filter = function (self, card)
    if card:getMark("zhuhun_shown") > 0 then
      return "general:"..card:getMark(zhuhun.name)
    end
  end,
})

return zhuhun
