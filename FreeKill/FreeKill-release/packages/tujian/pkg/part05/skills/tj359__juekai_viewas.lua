-- 伍孚 (tj359__wufu) / 绝忾 (tj359__juekai) -- attached view-as part:
-- "this turn you may use a card in your equip area as any basic card"
-- original (interaction modelled on tenyear/pkg/tenyear_huicui/skills/jiusi.lua, GPL-3.0)

local tj359__juekai_viewas = fk.CreateSkill {
  name = "tj359__juekai_viewas&",
}

Fk:loadTranslationTable{
  ["tj359__juekai_viewas&"] = "绝忾",
  [":tj359__juekai_viewas&"] = "本回合你可以将装备区的牌当作任意基本牌使用。",

  ["#tj359__juekai_viewas&"] = "绝忾：你可以将装备区的一张牌当任意基本牌使用",
}

tj359__juekai_viewas:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#tj359__juekai_viewas&",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("e"), to_select)
  end,
  interaction_helper = function(self, player, selected_cards)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(tj359__juekai_viewas.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj359__juekai_viewas.name, cards)
  end,
  enabled_at_play = function(self, player)
    return #player:getCardIds("e") > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getCardIds("e") > 0
  end,
})

return tj359__juekai_viewas
