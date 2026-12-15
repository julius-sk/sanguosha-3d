
local guifu = fk.CreateSkill{
  name = "sxfy__guifu",
}

Fk:loadTranslationTable{
  ["sxfy__guifu"] = "诡伏",
  [":sxfy__guifu"] = "每名角色的回合结束时，若你本回合受到过牌的伤害，你可以将一张【闪】当此牌对伤害来源使用。",

  ["#sxfy__guifu-invoke"] = "诡伏：你可以将一张【闪】当对应的牌对伤害来源使用",
}

guifu:addAuxActiveSkill("#sxfy__guifu_active", {
  card_num = 1,
  min_target_num = 1,
  expand_pile = function (self, player)
    return player:getHandlyIds(false)
  end,
  interaction = function (self, player)
    local all_choices = {}
    for k, _ in pairs(self.mapper) do
      table.insert(all_choices, k)
    end
    local choices = player:getViewAsCardNames(guifu.name, all_choices)
    if #choices == 0 then return end
    return UI.CardNameBox { choices = choices, all_choices = all_choices }
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).trueName == "jink"
  end,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if #selected_cards == 1 and self.interaction.data then
      local card = Fk:cloneCard(self.interaction.data, nil, nil, guifu.name, selected_cards)
      return table.contains(self.mapper[self.interaction.data], to_select) and
        card:getSkill(player):targetFilter(player, to_select, selected, {}, card, { bypass_distances = true, bypass_times = true })
    end
  end,
})

guifu:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guifu.name) and
      #player.room.logic:getActualDamageEvents(1, function(e)
        local damage = e.data
        return damage.to == player and damage.from and damage.card and not damage.from.dead and
          not player:isProhibited(damage.from, Fk:cloneCard(damage.card.name, nil, nil, guifu.name))
      end, Player.HistoryTurn) > 0 and
      #player:getHandlyIds() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local mapper = {}
    room.logic:getActualDamageEvents(1, function(e)
      local damage = e.data
      if damage.to == player and damage.from and damage.card then
        mapper[damage.card.name] = mapper[damage.card.name] or {}
        table.insertIfNeed(mapper[damage.card.name], damage.from)
      end
    end, Player.HistoryTurn)
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#sxfy__guifu_active",
      prompt = "#sxfy__guifu-invoke",
      extra_data = {
        mapper = mapper,
      },
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, cards = dat.cards, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    room:useCard({
      from = player,
      tos = dat.tos,
      card = Fk:cloneCard(dat.choice, nil, nil, guifu.name, dat.cards),
      extraUse = true,
    })
  end,
})

return guifu
