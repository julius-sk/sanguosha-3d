
local sidi = fk.CreateSkill{
  name = "ol_ex__sidi",
}

Fk:loadTranslationTable{
  ["ol_ex__sidi"] = "司敌",
  [":ol_ex__sidi"] = "结束阶段，你可以将任意区域的各一张非基本牌置为“司敌”牌。"..
  "一名角色的准备阶段，你可以移去任意张“司敌”牌，其此回合不能使用此颜色的伤害牌，且其此回合每使用一张此颜色的牌后，你摸一张牌。"..
  "此回合结束时，若其本回合未使用过伤害牌，你视为对其使用一张【杀】。",

  ["#ol_ex__sidi-ask"] = "司敌：你可以将任意区域各一张非基本牌置为“司敌”牌",
  ["#ol_ex__sidi-invoke"] = "司敌：移去任意张“司敌”牌，令 %dest 本回合不能使用同色伤害牌，使用同色牌后你摸一张牌",
  ["@ol_ex__sidi-turn"] = "司敌",

  ["$ol_ex__sidi1"] = "",
  ["$ol_ex__sidi2"] = "",
}

sidi:addAuxActiveSkill("#ol_ex__sidi_active", {
  min_card_num = 1,
  expand_pile = function (self, player)
    return player:getCardIds("j")
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return Fk:getCardById(to_select).type ~= Card.TypeBasic and
      not table.find(selected, function (id)
        return Fk:currentRoom():getCardArea(id) == Fk:currentRoom():getCardArea(to_select)
      end)
  end,
})

sidi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(sidi.name) and player.phase == Player.Finish and
      not player:isAllNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ol_ex__sidi_active",
      prompt = "#ol_ex__sidi-ask",
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    player:addToPile(sidi.name, event:getCostData(self).cards, false, sidi.name, player)
  end,
})

sidi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(sidi.name) and target.phase == Player.Start and
      not target.dead and #player:getPile(sidi.name) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = #player:getPile(sidi.name),
      include_equip = false,
      pattern = ".|.|.|"..sidi.name,
      prompt = "#ol_ex__sidi-invoke::"..target.id,
      skill_name = sidi.name,
      expand_pile = sidi.name,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    for _, id in ipairs(cards) do
      local card = Fk:getCardById(id)
      if card.color ~= Card.NoColor then
        room:addTableMarkIfNeed(player, "@ol_ex__sidi-turn", card:getColorString())
      end
    end
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, sidi.name, nil, true, player)
  end,
})

sidi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player == Fk:currentRoom():getCurrent() and card and card.is_damage_card then
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        if table.contains(p:getTableMark("@ol_ex__sidi-turn"), card:getColorString()) then
          return true
        end
      end
    end
  end,
})

sidi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player.room:getCurrent() and
      table.contains(player:getTableMark("@ol_ex__sidi-turn"), data.card:getColorString())
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, sidi.name)
  end,
})

sidi:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("@ol_ex__sidi-turn") ~= 0 and not target.dead and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from == target and use.card.is_damage_card
      end, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:useVirtualCard("slash", nil, player, target, sidi.name, true)
  end,
})

return sidi
