
local zhenjing_viewas = fk.CreateSkill {
  name = "zhenjing_viewas&",
}

Fk:loadTranslationTable{
  ["zhenjing_viewas&"] = "镇荆",
  [":zhenjing_viewas&"] = "本回合你可以将所有“镇荆”牌当一张普通锦囊牌使用。",

  ["#zhenjing_viewas"] = "镇荆：将所有“镇荆”牌当一张普通锦囊牌使用",
}

zhenjing_viewas:addEffect("viewas", {
  mute = true,
  pattern = ".|.|.|.|.|trick",
  prompt = "#zhenjing_viewas",
  filter_pattern = function (self, player, card_name, selected_cards)
    return {
      max_num = 0,
      min_num = 0,
      pattern = ".",
      subcards = player:getTableMark("@@zhenjing_use-turn"),
    }
  end,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    local all_names = Fk:getAllCardNames("t")
    return UI.CardNameBox {
      choices = player:getViewAsCardNames("zhenjing", all_names, player:getTableMark("@@zhenjing_use-turn")),
      all_choices = all_names,
    }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if Fk.all_card_types[self.interaction.data] == nil then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, "zhenjing", player:getTableMark("@@zhenjing_use-turn"))
  end,
  before_use = function (self, player, use)
    local room = player.room
    room:handleAddLoseSkills(player, "-zhenjing_viewas&", nil, false, true)
    room:setPlayerMark(player, "@@zhenjing_use-turn", 0)
  end,
  enabled_at_play = function(self, player)
    return table.every(player:getTableMark("@@zhenjing_use-turn"), function (id)
      return table.contains(player:getCardIds("he"), id)
    end)
  end,
  enabled_at_response = function (self, player, response)
    return not response and
      table.every(player:getTableMark("@@zhenjing_use-turn"), function (id)
        return table.contains(player:getCardIds("he"), id)
      end)
  end,
})

return zhenjing_viewas
