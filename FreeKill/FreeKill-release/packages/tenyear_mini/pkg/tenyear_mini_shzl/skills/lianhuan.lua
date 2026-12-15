
local lianhuan = fk.CreateSkill {
  name = "ty_m__lianhuan",
}

Fk:loadTranslationTable{
  ["ty_m__lianhuan"] = "连环",
  [":ty_m__lianhuan"] = "出牌阶段，你可以将一张♣牌当【铁索连环】使用或重铸。"..
  "你使用【铁索连环】指定目标后，可以弃置每个目标各一张牌。你重铸【铁索连环】后，随机获得弃牌堆中一张其他花色的牌。",

  ["#ty_m__lianhuan"] = "连环：你可以将一张♣牌当【铁索连环】使用或重铸",
  ["#ty_m__lianhuan-invoke"] = "连环：是否弃置每名目标各一张牌？",
  ["#ty_m__lianhuan-discard"] = "连环：弃置 %dest 一张牌",

  ["$ty_m__lianhuan1"] = "",
  ["$ty_m__lianhuan2"] = "",
}


lianhuan:addEffect("active", {
  mute = true,
  prompt = "#ty_m__lianhuan",
  card_num = 1,
  min_target_num = 0,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).suit == Card.Club
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected_cards == 1 then
      local card = Fk:cloneCard("iron_chain")
      card:addSubcard(selected_cards[1])
      card.skillName = lianhuan.name
      return player:canUse(card) and card.skill:targetFilter(player, to_select, selected, selected_cards, card)
    end
  end,
  feasible = function (self, player, selected, selected_cards)
    if #selected_cards == 1 then
      if #selected == 0 then
        return table.contains(player:getCardIds("he"), selected_cards[1])
      else
        local card = Fk:cloneCard("iron_chain")
        card:addSubcard(selected_cards[1])
        card.skillName = lianhuan.name
        return card.skill:feasible(player, selected, {}, card)
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:broadcastSkillInvoke(lianhuan.name)
    if #effect.tos == 0 then
      room:notifySkillInvoked(player, lianhuan.name, "drawcard")
      room:recastCard(effect.cards, player, lianhuan.name)
      if not player.dead then
        local suits = { "spade", "heart", "club", "diamond" }
        for _, id in ipairs(effect.cards) do
          table.removeOne(suits, Fk:getCardById(id):getSuitString())
        end
        local suit_pattern = table.concat(suits, ",")
        local card = room:getCardsFromPileByRule(".|.|" .. suit_pattern, 1, "discardPile")
        if #card > 0 then
          room:obtainCard(player, card, false, fk.ReasonJustMove, player, lianhuan.name)
        end
      end
    else
      room:notifySkillInvoked(player, lianhuan.name, "control")
      room:sortByAction(effect.tos)
      room:useVirtualCard("iron_chain", effect.cards, player, effect.tos, lianhuan.name)
    end
  end,
})

lianhuan:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianhuan.name) and
      data.card.trueName == "iron_chain" and data.firstTarget and
      table.find(data.use.tos, function (p)
        return not p:isNude() and not p.dead
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = lianhuan.name,
      prompt = "#ty_m__lianhuan-invoke",
    }) then
      event:setCostData(self, { tos = data.use.tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.simpleClone(data.use.tos)
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if p == player then
        room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = lianhuan.name,
          prompt = "#ty_m__lianhuan-discard::"..p.id,
          cancelable = false,
        })
      else
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "he",
          skill_name = lianhuan.name,
          prompt = "#ty_m__lianhuan-discard::"..p.id,
        })
        room:throwCard(id, lianhuan.name, p, player)
      end
    end
  end,
})

lianhuan:addEffect(fk.AfterCardsMove, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(lianhuan.name) then
      for _, move in ipairs(data) do
        if move.from == player and move.skillName == "recast" then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = { "spade", "heart", "club", "diamond" }
    for _, move in ipairs(data) do
      if move.from == player and move.skillName == "recast" then
        for _, info in ipairs(move.moveInfo) do
          table.removeOne(suits, Fk:getCardById(info.cardId):getSuitString())
        end
      end
    end
    local suit_pattern = table.concat(suits, ",")
    local card = room:getCardsFromPileByRule(".|.|" .. suit_pattern, 1, "discardPile")
    if #card > 0 then
      room:obtainCard(player, card, false, fk.ReasonJustMove, player, lianhuan.name)
    end
  end,
})

return lianhuan
