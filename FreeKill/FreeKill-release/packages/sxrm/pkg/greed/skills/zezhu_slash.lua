
local skill = fk.CreateSkill {
  name = "#zezhu__slash_skill",
}

local slash_skill = Fk.skills["slash_skill"] --[[ @as CardSkill ]]

skill:addEffect("cardskill", {
  prompt = function (self, player, selected_cards, selected_targets, extra_data)
    return "#zezhu:::"..((#Fk:currentRoom().alive_players + 1) // 2)
  end,
  can_use = function(self, player, card, extra_data)
    return not player:prohibitUse(card)
  end,
  min_target_num = function (self, player)
    return (#Fk:currentRoom().alive_players + 1) // 2
  end,
  mod_target_filter = Util.TrueFunc,
  target_filter = slash_skill.targetFilter,
  feasible = function (self, player, selected, selected_cards)
    return #selected >= ((#Fk:currentRoom().alive_players + 1) // 2)
  end,
  on_effect = slash_skill.onEffect,
})

return skill
