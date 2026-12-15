
local zezhu = fk.CreateSkill {
  name = "zezhu",
}

Fk:loadTranslationTable{
  ["zezhu"] = "择主",
  [":zezhu"] = "若你的手牌数全场最多，你可以将所有手牌当一张无距离次数限制的【杀】对至少半数角色使用；"..
  "此牌于结算中被第二次抵消时，抵消角色获得之。",

  ["#zezhu"] = "择主：将所有手牌当一张无距离次数限制的【杀】对至少%arg名角色使用",
}

zezhu:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = function (self, player, selected_cards, selected)
    return "#zezhu:::"..((#Fk:currentRoom().alive_players + 1) // 2)
  end,
  filter_pattern = function (self, player, card_name, selected_cards)
    return {
      max_num = 0,
      min_num = 0,
      pattern = ".|.|.|hand",
      subcards = player:getCardIds("h"),
    }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local card = Fk:cloneCard("slash")
    card:addSubcards(player:getCardIds("h"))
    card.skillName = zezhu.name
    return card
  end,
  before_use = function (self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return not player:isKongcheng() and
      table.every(Fk:currentRoom().alive_players, function (p)
        return player:getHandcardNum() >= p:getHandcardNum()
      end)
  end,
  enabled_at_response = function (self, player, response)
    return not response and not player:isKongcheng() and
      table.every(Fk:currentRoom().alive_players, function (p)
        return player:getHandcardNum() >= p:getHandcardNum()
      end)
  end,
})

zezhu:addEffect("targetmod", {
  extra_target_func = function (self, player, skill, card)
    if card and table.contains(card.skillNames, zezhu.name) then
      return 999
    end
  end,
  bypass_distances = function (self, player, skill, card, to)
    return card and table.contains(card.skillNames, zezhu.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, zezhu.name)
  end,
})

zezhu:addEffect("filter", {
  card_skill_filter = function (self, card, player)
    if table.contains(card.skillNames, zezhu.name) then
      return "#zezhu__slash_skill"
    end
  end,
})

zezhu:addEffect(fk.CardEffectCancelledOut, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if table.contains(data.card.skillNames, zezhu.name) and
      data.to == player and not player.dead and
      player.room:getCardArea(data.card) == Card.Processing then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event and use_event.data.card == data.card then
        local effect_events = use_event:searchEvents(GameEvent.CardEffect, 2, function (e)
          return e.data.card == data.card and e.data.isCancellOut
        end)
        return #effect_events == 2 and effect_events[2].data == data
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(data.card, Card.PlayerHand, player,fk.ReasonJustMove, zezhu.name, nil, true, player)
  end,
})

return zezhu
