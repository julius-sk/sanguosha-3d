local lianhuan = fk.CreateSkill {
  name = "huamao__lianhuan",
  dynamic_desc = function (self, player, lang)
    if player:getTableMark("huamao_suit")[self.name] then
      return self.name.."_inner:"..player:getTableMark("huamao_suit")[self.name]
    end
  end,
}

Fk:loadTranslationTable{
  ["huamao__lianhuan"] = "连环",
  [":huamao__lianhuan"] = "你可以将一张♣手牌当【铁索连环】使用或重铸。",

  [":huamao__lianhuan_inner"] = "你可以将一张{1}手牌当【铁索连环】使用或重铸。",

  ["#huamao__lianhuan"] = "连环：你可以将一张%arg手牌当【铁索连环】使用或重铸",
}

lianhuan:addEffect("active", {
  mute = true,
  prompt = function (self, player)
    return "#huamao__lianhuan:::"..(player:getTableMark("huamao_suit")[lianhuan.name] or "log_club")
  end,
  card_num = 1,
  min_target_num = 0,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getHandlyIds(), to_select) and
      Fk:getCardById(to_select):getSuitString(true) == (player:getTableMark("huamao_suit")[lianhuan.name] or "log_club")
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
        return table.contains(player:getCardIds("h"), selected_cards[1])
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
    else
      room:notifySkillInvoked(player, lianhuan.name, "control")
      room:sortByAction(effect.tos)
      room:useVirtualCard("iron_chain", effect.cards, player, effect.tos, lianhuan.name)
    end
  end,
})

return lianhuan
