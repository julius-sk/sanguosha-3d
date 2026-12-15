
local caishi = fk.CreateSkill {
  name = "ofl2__caishi",
  max_branches_use_time = function(self, player)
    local ret = {}
    for i = 1, 10 do
      ret[tostring(i)] = {
        [Player.HistoryTurn] = 1,
      }
    end
    return ret
  end,
}

Fk:loadTranslationTable{
  ["ofl2__caishi"] = "才诗",
  [":ofl2__caishi"] = "每回合每种字数限一次，你可以将一张牌当做任意字数相等的基本牌或普通锦囊牌使用。",

  ["#ofl2__caishi"] = "才诗：将一张牌当牌名字数相等的牌使用",
}

caishi:addEffect("viewas", {
  pattern = ".",
  prompt = "#ofl2__caishi",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(caishi.name, all_names)
    names = table.filter(names, function (name)
      return caishi:withinBranchTimesLimit(player, tostring(Fk:cloneCard(name):getNameLength()), Player.HistoryTurn)
    end)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and self.interaction.data and
      Fk:cloneCard(self.interaction.data):getNameLength() == Fk:getCardById(to_select):getNameLength()
  end,
  view_as = function(self, player, cards)
    if #cards == 0 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcards(cards)
    card.skillName = caishi.name
    return card
  end,
  before_use = function(self, player, use)
    player:addSkillBranchUseHistory(caishi.name, tostring(use.card:getNameLength()), 1)
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
  enabled_at_nullification = function (self, player, data)
    return caishi:withinBranchTimesLimit(player, "4", Player.HistoryTurn)
  end,
})

return caishi
