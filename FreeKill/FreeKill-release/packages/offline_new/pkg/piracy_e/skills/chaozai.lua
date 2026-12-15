local chaozai = fk.CreateSkill {
  name = "mrss__chaozai",
}

Fk:loadTranslationTable{
  ["mrss__chaozai"] = "超载",
  [":mrss__chaozai"] = "你可以消耗1点能量，将一张牌当数值+1的基本牌使用。",

  ["#mrss__chaozai"] = "超载：消耗1点能量，将一张牌当数值+1的基本牌使用",
}

local U = require "packages.offline_new.ofl_util"

chaozai:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#mrss__chaozai",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(chaozai.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data or #cards ~= 1 then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcards(cards)
    card.skillName = chaozai.name
    return card
  end,
  before_use = function(self, player, use)
    U.costEnergy(player, 1, "mrss")
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@!mrss_energy") > 0
  end,
  enabled_at_response = function(self, player, response)
    if response then return end
    return player:getMark("@!mrss_energy") > 0
  end,
})

chaozai:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, chaozai.name)
  end,
  on_refresh = function(self, event, target, player, data)
    if data.card.is_damage_card then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    elseif data.card.name == "peach" then
      data.additionalRecover = (data.additionalRecover or 0) + 1
    elseif data.card.name == "analeptic" then
      if data.extra_data and data.extra_data.analepticRecover then
        data.additionalRecover = (data.additionalRecover or 0) + 1
      else
        data.extra_data = data.extra_data or {}
        data.extra_data.additionalDrank = (data.extra_data.additionalDrank or 0) + 1
      end
    end
  end,
})

return chaozai
