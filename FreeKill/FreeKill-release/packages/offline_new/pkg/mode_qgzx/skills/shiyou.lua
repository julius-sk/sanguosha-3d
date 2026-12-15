
local shiyou = fk.CreateSkill {
  name = "shiyou",
}

Fk:loadTranslationTable{
  ["shiyou"] = "拾忧",
  [":shiyou"] = "当其他角色于弃牌阶段弃置的牌进入弃牌堆时，你可以获得其中任意张花色各不同的牌。",

  ["#shiyou-prey"] = "拾忧：你可以获得其中任意张花色各不同的牌",

  ["$shiyou"] = "忧愁可拾，烦苦可消。",
}

Fk:addPoxiMethod{
  name = shiyou.name,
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

shiyou:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shiyou.name) and
      player.room.current.phase == Player.Discard and player.phase ~= Player.Discard then
      for _, move in ipairs(data) do
        if move.from and move.from ~= player and move.from.phase == Player.Discard and
          move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              table.contains(player.room.discard_pile, info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shiyou.name,
      prompt = "#shiyou-prey",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.from and move.from ~= player and move.from.phase == Player.Discard and
        move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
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
      skill_name = shiyou.name,
      card_map = cards,
      prompt = "#shiyou-prey",
      free_arrange = false,
      box_size = 0,
      max_limit = { #cards, 4 },
      min_limit = { 0, #get },
      poxi_type = shiyou.name,
      default_choice = { {}, get },
    })[2]
    if #get > 0 then
      room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonJustMove, shiyou.name, nil, true, player)
    end
  end,
})

shiyou:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return shiyou
