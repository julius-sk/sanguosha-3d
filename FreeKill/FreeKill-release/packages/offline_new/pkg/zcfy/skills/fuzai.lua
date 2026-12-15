
local fuzai = fk.CreateSkill {
  name = "sxfy__fuzai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["sxfy__fuzai"] = "覆载",
  [":sxfy__fuzai"] = "锁定技，你手牌中的装备牌只能当【借刀杀人】或【无中生有】使用，且使用时摸一张牌。",

  ["#sxfy__fuzai"] = "覆载：你的装备牌只能当【借刀杀人】或【无中生有】使用，使用时摸一张牌",
}

fuzai:addEffect("viewas", {
  anim_type = "drawcard",
  prompt = "#sxfy__fuzai",
  pattern = "collateral,ex_nihilo",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|hand|.|equip",
  },
  interaction_helper = function(self, player, selected_cards)
    local all_names = { "collateral", "ex_nihilo" }
    local names = player:getViewAsCardNames(fuzai.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if self.interaction.data == nil or #cards ~= 1 then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, fuzai.name, cards)
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})

fuzai:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:hasSkill(fuzai.name) and card and
      card.type == Card.TypeEquip and table.contains(player:getCardIds("h"), card.id)
  end,
})

fuzai:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, fuzai.name) and not player.dead
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, fuzai.name)
  end,
})

return fuzai
