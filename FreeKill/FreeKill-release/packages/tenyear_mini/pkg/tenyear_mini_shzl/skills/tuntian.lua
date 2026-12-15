
local tuntian = fk.CreateSkill {
  name = "ty_m__tuntian",
  derived_piles = "dengai_field",
}

Fk:loadTranslationTable {
  ["ty_m__tuntian"] = "屯田",
  [":ty_m__tuntian"] = "当你于回合外失去牌后，或于回合内因弃置而失去基本牌时，你可以进行判定，若结果为<font color='red'>♥</font>，你获得之；"..
  "若结果不为<font color='red'>♥</font>，你将生效后的判定牌置于你的武将牌上，称为“田”；你计算与其他角色的距离-X（X为“田”的数量）。",

  ["$ty_m__tuntian1"] = "",
  ["$ty_m__tuntian2"] = "",
}

tuntian:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tuntian.name) then
      if player.room.current == player then
        for _, move in ipairs(data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId).type == Card.TypeBasic then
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