local wushen = fk.CreateSkill{
  name = "ofl2__wushen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ofl2__wushen"] = "武神",
  [":ofl2__wushen"] = "锁定技，你手牌中的<font color='red'>♥</font>牌视为【杀】；"..
  "你使用<font color='red'>♥</font>【杀】无距离次数限制且不能被响应；"..
  "其他角色的<font color='red'>♥</font>牌因弃置而置入弃牌堆后，你可以获得之。",

  ["#ofl2__wushen-choose"] = "武神：选择要获得的牌",

  ["$ofl2__wushen1"] = "千里追魂，一刀索命！",
  ["$ofl2__wushen2"] = "鬼龙斩月刀！",
}

wushen:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushen.name) and
      data.card.trueName == "slash" and data.card.suit == Card.Heart
  end,
  on_use = function(self, event, target, player, data)
    if not data.extraUse then
      data.extraUse = true
      player:addCardUseHistory(data.card.trueName, -1)
    end
    data:setDisresponsive()
  end,
})

wushen:addEffect("filter", {
  mute = true,
  card_filter = function(self, to_select, player)
    return player:hasSkill(wushen.name) and to_select.suit == Card.Heart and
    table.contains(player:getCardIds("h"), to_select.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", Card.Heart, card.number)
  end,
})

wushen:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:hasSkill(wushen.name) and card:matchVSPattern("slash|.|heart")
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and player:hasSkill(wushen.name) and card:matchVSPattern("slash|.|heart")
  end,
})

wushen:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wushen.name) then
      local ids = {}
      for _, move in ipairs(data) do
        if move.from and move.from ~= player and move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              Fk:getCardById(info.cardId).suit == Card.Heart then
              table.insertIfNeed(ids, info.cardId)
            end
          end
        end
      end
      ids = table.filter(ids, function (id)
        return table.contains(player.room.discard_pile, id)
      end)
      ids = player.room.logic:moveCardsHoldingAreaCheck(ids)
      if #ids > 0 then
        event:setCostData(self, { cards = ids })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = table.simpleClone(event:getCostData(self).cards or {})
    if #ids > 1 then
      local cards, _ = room:askToChooseCardsAndChoice(player, {
        cards = ids,
        choices = {"OK"},
        skill_name = wushen.name,
        prompt = "#ofl2__wushen-choose",
        cancel_choices = { "get_all" },
        min_num = 1,
        max_num = #ids,
      })
      if #cards > 0 then
        ids = cards
      end
    end
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, wushen.name, nil, true, player)
  end,
})

return wushen
