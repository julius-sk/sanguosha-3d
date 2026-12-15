
local wanrong = fk.CreateSkill {
  name = "wzzz__wanrong",
}

Fk:loadTranslationTable{
  ["wzzz__wanrong"] = "婉容",
  [":wzzz__wanrong"] = "当你使用或弃置<font color='red'>♦</font>牌时，你可以摸一张牌。",

  ["$wzzz__wanrong1"] = "呵哼哼~",
  ["$wzzz__wanrong2"] = "看这里，看这里哦~",
}

wanrong:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanrong.name) and
      data.card.suit == Card.Diamond
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, wanrong.name)
  end,
})

wanrong:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wanrong.name) then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard.suit == Card.Diamond and
              (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, wanrong.name)
  end,
})

return wanrong
