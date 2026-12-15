
local lianhuan = fk.CreateSkill({
  name = "mou__lianhuan",
})

Fk:loadTranslationTable{
  ["mou__lianhuan"] = "连环",
  [":mou__lianhuan"] = "你可以将一张♣牌当【铁索连环】使用或重铸。你可以为每回合首次指定连环状态目标的牌增加任意名处于连环状态的目标。",

  ["#mou__lianhuan"] = "连环：你可以将一张♣牌当【铁索连环】使用或重铸",
  ["#mou__lianhuan-choose"] = "连环：你可以为此%arg增加任意处于连环状态的目标",

  ["$mou__lianhuan1"] = "任凭潮涌，连环无惧！",
  ["$mou__lianhuan2"] = "并排横江，可利水战！",
}

lianhuan:addEffect("active", {
  mute = true,
  card_num = 1,
  min_target_num = 0,
  prompt = "#mou__lianhuan",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).suit == Card.Club
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected_cards ~= 1 then return end
    local card = Fk:cloneCard("iron_chain", nil, nil, lianhuan.name, selected_cards)
    return card.skill:canUse(player, card) and card.skill:targetFilter(player, to_select, selected, selected_cards, card) and
      not player:prohibitUse(card) and not player:isProhibited(to_select, card)
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if #selected_cards == 1 then
      if #selected > 0 then
        return true
      else
        return table.contains(player:getCardIds("he"), selected_cards[1])
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:broadcastSkillInvoke(lianhuan.name)
    if #effect.tos == 0 then
      room:notifySkillInvoked(player, lianhuan.name, "drawcard")
      room:recastCard(effect.cards, player, lianhuan.name)
    else
      room:notifySkillInvoked(player, lianhuan.name, "control")
      room:sortByAction(effect.tos)
      room:useVirtualCard("iron_chain", effect.cards, player, effect.tos, lianhuan.name)
    end
  end,
})

lianhuan:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(lianhuan.name) and
      data.extra_data and data.extra_data.mou__lianhuan and
      table.find(data:getExtraTargets({ bypass_distances = true }), function (p)
        return p.chained
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data:getExtraTargets({ bypass_distances = true }), function (p)
      return p.chained
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = #targets,
      prompt = "#mou__lianhuan-choose:::"..data.card:toLogString(),
      skill_name = lianhuan.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos)
  end,

  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(lianhuan.name, true) and
      player:getMark("mou__lianhuan-turn") == 0 and
      table.find(data.tos, function (p)
        return p.chained
      end)
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.mou__lianhuan = true
    player.room:setPlayerMark(player, "mou__lianhuan-turn", 1)
  end,
})

return lianhuan
