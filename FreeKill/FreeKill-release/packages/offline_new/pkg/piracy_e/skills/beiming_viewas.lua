
local beiming_viewas = fk.CreateSkill {
  name = "ofl__beiming_viewas&",
}

Fk:loadTranslationTable{
  ["ofl__beiming_viewas&"] = "孛明",
  [":ofl__beiming_viewas&"] = "你可以将因〖孛明〗获得的装备牌当作【酒】或无距离限制且无视防具的【杀】使用。",

  ["#ofl__beiming_viewas&"] = "孛明：将“孛明”装备当【酒】或无距离限制且无视防具的【杀】使用",
}

beiming_viewas:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash,analeptic",
  prompt = "#ofl__beiming_viewas&",
  interaction = function(self, player)
    local all_names = table.filter(Fk:getAllCardNames("b"), function (name)
      return Fk:cloneCard(name).trueName == "slash" or name == "analeptic"
    end)
    local names = player:getViewAsCardNames(beiming_viewas.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select):getMark("@@ofl__beiming-inhand") > 0
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = beiming_viewas.name
    return card
  end,
  enabled_at_play = function (self, player)
    return table.find(player:getCardIds("he"), function (id)
      return Fk:getCardById(id):getMark("@@ofl__beiming-inhand") > 0 and
        #player:getViewAsCardNames(beiming_viewas.name, { "slash", "analeptic" }, { id }, {}, { bypass_distances = true }) > 0
    end)
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      table.find(player:getCardIds("he"), function (id)
        return Fk:getCardById(id):getMark("@@ofl__beiming-inhand") > 0 and
          #player:getViewAsCardNames(beiming_viewas.name, { "slash", "analeptic" }, { id }, {}, { bypass_distances = true }) > 0
      end)
  end,
})

beiming_viewas:addEffect(fk.TargetSpecified, {
  can_refresh = function (self, event, target, player, data)
    return table.contains(data.card.skillNames, beiming_viewas.name) and data.card.trueName == "slash" and not data.to.dead
  end,
  on_refresh = function (self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})

beiming_viewas:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return card and table.contains(card.skillNames, beiming_viewas.name)
  end,
})

return beiming_viewas
