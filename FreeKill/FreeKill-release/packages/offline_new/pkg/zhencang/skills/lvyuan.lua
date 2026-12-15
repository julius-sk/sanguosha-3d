local lvyuan = fk.CreateSkill {
  name = "qshm__lvyuan",
}

Fk:loadTranslationTable{
  ["qshm__lvyuan"] = "虑远",
  [":qshm__lvyuan"] = "结束阶段，你可以弃置任意张牌并摸等量的牌，然后若你以此法弃置了至少两张牌且颜色相同，" ..
  "直到你的下回合开始时，当你失去另一种颜色的一张手牌后，你摸一张牌。",

  ["#qshm__lvyuan-discard"] = "虑远：弃置任意张牌并摸等量的牌",
  ["@qshm__lvyuan"] = "虑远",

  ["$qshm__lvyuan1"] = "天下乱百姓难安，广施与救济流民。",
  ["$qshm__lvyuan2"] = "大丈夫志在匡国，何困于一家之事。",
}

lvyuan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(lvyuan.name) and
      player.phase == Player.Finish and not player:isNude()
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = #player:getCardIds("he"),
      include_equip = true,
      skill_name = lvyuan.name,
      cancelable = false,
      prompt = "#qshm__lvyuan-discard",
    } )
    local yes = table.every(cards, function(id)
      return Fk:getCardById(id):compareColorWith(Fk:getCardById(cards[1]))
    end)
    local color = Fk:getCardById(cards[1])
    if player.dead then return end
    player:drawCards(#cards, lvyuan.name)
    if #cards < 1 then return end
    if yes then
      room:setPlayerMark(player, "@qshm__lvyuan", color == Card.Black and "red" or "black")
    end
  end,
})

lvyuan:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@qshm__lvyuan", 0)
  end
})

lvyuan:addEffect(fk.AfterCardsMove, {
  is_delay_effect = true,
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if player:getMark("@qshm__lvyuan") == 0 or not player:isAlive() then return false end
    for _, move in ipairs(data) do
      if move.from == player and (move.to ~= move.from or not table.contains({ Card.PlayerEquip, Card.PlayerHand }, move.toArea)) then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId):getColorString() == player:getMark("@qshm__lvyuan") and info.fromArea == Card.PlayerHand then
            return true
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local num = 0
    for _, move in ipairs(data) do
      if move.from == player and (move.to ~= move.from or not table.contains({ Card.PlayerEquip, Card.PlayerHand }, move.toArea)) then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId):getColorString() == player:getMark("@qshm__lvyuan") and info.fromArea == Card.PlayerHand then
            num = num + 1
          end
        end
      end
    end
    player:drawCards(num, lvyuan.name)
  end
})

return lvyuan
