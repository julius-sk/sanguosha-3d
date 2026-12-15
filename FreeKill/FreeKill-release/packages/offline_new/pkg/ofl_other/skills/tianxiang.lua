local tianxiang = fk.CreateSkill{
  name = "ofl_ex__tianxiang",
}

Fk:loadTranslationTable {
  ["ofl_ex__tianxiang"] = "天香",
  [":ofl_ex__tianxiang"] = "当你受到伤害时，你可以弃置一张<font color='red'>♥</font>牌防止之；"..
  "当你正面朝上失去<font color='red'>♥</font>牌后，你可以将之交给一名其他角色，其于此回合结束时失去1点体力（不叠加）。",

  ["#ofl_ex__tianxiang-discard"] = "天香：弃置一张<font color='red'>♥</font>牌，防止你受到的伤害",
  ["#ofl_ex__tianxiang-give"] = "天香：你可以将失去的<font color='red'>♥</font>牌交给一名角色，其此回合结束时失去1点体力",
  ["@@ofl_ex__tianxiang-turn"] = "天香",

  ["$ofl_ex__tianxiang1"] = "",
  ["$ofl_ex__tianxiang2"] = "",
}

tianxiang:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianxiang.name) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tianxiang.name,
      pattern = ".|.|heart",
      prompt = "#ofl_ex__tianxiang-discard",
      cancelable = true,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    player.room:throwCard(event:getCostData(self).cards, tianxiang.name, player, player)
  end,
})

tianxiang:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tianxiang.name) then
      for _, move in ipairs(data) do
        if move.from == player and (move.moveVisible == nil or move.moveVisible) then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard.suit == Card.Heart and
              (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              table.find(player.room:getOtherPlayers(player, false), function (p)
                return player.room:getCardOwner(info.cardId) ~= p
              end) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.from == player and (move.moveVisible == nil or move.moveVisible) then
        for _, info in ipairs(move.moveInfo) do
          if info.beforeCard.suit == Card.Heart and
            (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl_ex__tianxiang_active",
      prompt = "#ofl_ex__tianxiang-give",
      cancelable = true,
      extra_data = {
        cards = cards,
      }
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "@@ofl_ex__tianxiang-turn", 1)
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, to, fk.ReasonGive, tianxiang.name, nil, true, player)
  end,
})

tianxiang:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:getMark("@@ofl_ex__tianxiang-turn") > 0
  end,
  on_use = function (self, event, target, player, data)
    player.room:loseHp(player, 1, tianxiang.name)
  end,
})

return tianxiang