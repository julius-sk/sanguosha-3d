
local zaoxian = fk.CreateSkill({
  name = "ofl_shi2__zaoxian",
})

Fk:loadTranslationTable{
  ["ofl_shi2__zaoxian"] = "凿险",
  [":ofl_shi2__zaoxian"] = "你可以移去对应数量的“田”，视为使用一张：3.【无中生有】；5.【无懈可击】；7.【五谷丰登】且目标由你选择。",

  ["#ofl_shi2__zaoxian"] = "凿险：移去对应数量的“田”，视为使用：<br>3-【无中生有】；5-【无懈可击】；7-【五谷丰登】（目标由你选择）",
  ["#ofl_shi2__zaoxian_ex_nihilo"] = "凿险：移去三张“田”，视为使用【无中生有】",
  ["#ofl_shi2__zaoxian_nullification"] = "凿险：移去五张“田”，视为使用【无懈可击】",
  ["#ofl_shi2__zaoxian_amazing_grace"] = "凿险：移去七张“田”，视为使用【五谷丰登】（目标由你选择）",

  ["$ofl_shi2__zaoxian1"] = "效五丁开山，过蜀地天险。",
  ["$ofl_shi2__zaoxian2"] = "为国征战何惧险，高山亦可为平原。",
}

zaoxian:addEffect("viewas", {
  pattern = "ex_nihilo,nullification,amazing_grace",
  prompt = function (self, player, selected_cards, selected)
    if #selected_cards == 3 then
      return "#ofl_shi2__zaoxian_ex_nihilo"
    elseif #selected_cards == 5 then
      return "#ofl_shi2__zaoxian_nullification"
    elseif #selected_cards == 7 then
      return "#ofl_shi2__zaoxian_amazing_grace"
    end
    return "#ofl_shi2__zaoxian"
  end,
  expand_pile = "ofl_shi2_field",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  card_filter = function (self, player, to_select, selected)
    return table.contains(player:getPile("ofl_shi2_field"), to_select) and #selected < 7
  end,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    if #selected_cards == 7 then
      return player:canUseTo(Fk:cloneCard("amazing_grace", nil, nil, zaoxian.name), to_select)
    else
      return false
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected_cards == 3 then
      return #selected == 0
    elseif #selected_cards == 5 then
      return #selected == 0
    elseif #selected_cards == 7 then
      return #selected > 0
    end
    return false
  end,
  view_as = function(self, player, cards)
    if #cards == 3 then
      return Fk:cloneCard("ex_nihilo", nil, nil, zaoxian.name)
    elseif #cards == 5 then
      return Fk:cloneCard("nullification", nil, nil, zaoxian.name)
    elseif #cards == 7 then
      return nil
    end
  end,
  on_use = function (self, room, effect, card, params)
    local player = effect.from
    if table.contains({ 3, 5 ,7 }, #effect.cards) then
      room:moveCardTo(effect.cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, zaoxian.name, nil, true, player)
      if card then
        return ViewAsSkill:onUse(room, effect, card, params)
      else
        room:sortByAction(effect.tos)
        room:useVirtualCard("amazing_grace", nil, player, effect.tos, zaoxian.name)
      end
    end
  end,
  enabled_at_play = function (self, player)
    return #player:getPile("ofl_shi2_field") >= 3
  end,
  enabled_at_response = function (self, player, response)
    return not response and #player:getPile("ofl_shi2_field") >= 3
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getPile("ofl_shi2_field") >= 5
  end,
})

return zaoxian
