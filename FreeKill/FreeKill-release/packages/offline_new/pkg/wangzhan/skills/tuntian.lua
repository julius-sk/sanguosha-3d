
local tuntian = fk.CreateSkill {
  name = "wzzz__tuntian",
  derived_piles = "dengai_field",
}

Fk:loadTranslationTable {
  ["wzzz__tuntian"] = "屯田",
  [":wzzz__tuntian"] = "当你于回合外失去牌后，或你于回合内弃置【杀】后，你可以进行判定，若结果不为<font color='red'>♥</font>，"..
  "将判定牌置于你的武将牌上，称为“田”；若结果为<font color='red'>♥</font>，则你获得此判定牌；你计算与其他角色的距离-X（X为“田”的数量）。",

  ["$wzzz__tuntian1"] = "兵精粮足，决胜千里。",
  ["$wzzz__tuntian2"] = "积蓄粮草，准备应战。",
}

tuntian:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tuntian.name) then
      if player.room.current == player then
        for _, move in ipairs(data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId).trueName == "slash" then
                return true
              end
            end
          end
        end
      else
        for _, move in ipairs(data) do
          if move.from == player and (move.to ~= player or (move.toArea ~= Card.PlayerHand and move.toArea ~= Card.PlayerEquip)) then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = tuntian.name,
      pattern = ".|.|^heart",
    }
    room:judge(judge)
  end,
})

tuntian:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tuntian.name) and data.reason == tuntian.name
  end,
  on_use = function(self, event, target, player, data)
    if player.room:getCardArea(data.card) == Card.Processing then
      if data.card.suit == Card.Heart then
        player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, tuntian.name)
      else
        player:addToPile("dengai_field", data.card, true, tuntian.name)
      end
    end
  end,
})

tuntian:addEffect("distance", {
  correct_func = function(self, from, to, card)
    if from:hasSkill(tuntian.name) then
      return -#table.filter(from:getPile("dengai_field"), function(id)
        return not (card and table.contains(Card:getIdList(card), id))
      end)
    end
  end,
})

return tuntian