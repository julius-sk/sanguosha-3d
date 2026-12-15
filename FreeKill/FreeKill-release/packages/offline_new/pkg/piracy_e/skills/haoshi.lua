local haoshi = fk.CreateSkill {
  name = "ofl_ex2__haoshi",
}

Fk:loadTranslationTable{
  ["ofl_ex2__haoshi"] = "好施",
  [":ofl_ex2__haoshi"] = "摸牌阶段，你可以多摸两张牌，然后若你的手牌数唯一最多，你视为使用一张从你的手牌挑选的【五谷丰登】。",

  ["$ofl_ex2__haoshi1"] = "天下乱百姓难安，广施与救济流民。",
  ["$ofl_ex2__haoshi2"] = "大丈夫志在匡国，何困于一家之事。",
}

haoshi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2
  end,
})

haoshi:addEffect(fk.AfterDrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:usedSkillTimes(haoshi.name, Player.HistoryPhase) > 0 and
      table.every(player.room:getOtherPlayers(player, false), function (p)
        return p:getHandcardNum() < player:getHandcardNum()
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:cloneCard("amazing_grace")
    card.skillName = haoshi.name
    if player:prohibitUse(card) then return end
    local targets = table.filter(room.alive_players, function (p)
      return not player:isProhibited(p, card)
    end)
    if #targets == 0 then return end
    room:useCard{
      from = player,
      tos = targets,
      card = card,
      extra_data = {
        orig_cards = player:getCardIds("h"),
      }
    }
  end,
})

haoshi:addEffect(fk.BeforeCardsMove, {
  can_refresh = function (self, event, target, player, data)
    if not player.dead then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        if use.from == player and table.contains(use.card.skillNames, haoshi.name) then
          for _, move in ipairs(data) do
            if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonPutIntoDiscardPile then
              for _, info in ipairs(move.moveInfo) do
                if table.contains(use.extra_data.AGFilled or {}, info.cardId) then
                  return true
                end
              end
            end
          end
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if use_event == nil then return end
    local use = use_event.data
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonPutIntoDiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(use.extra_data.AGFilled or {}, info.cardId) then
            move.to = player
            move.toArea = Card.PlayerHand
            move.moveReason = fk.ReasonJustMove
            move.skillName = haoshi.name
            break
          end
        end
      end
    end
  end,
})

return haoshi
