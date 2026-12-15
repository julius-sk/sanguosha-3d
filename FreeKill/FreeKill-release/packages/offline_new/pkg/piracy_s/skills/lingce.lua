
local lingce = fk.CreateSkill {
  name = "ofl__lingce",
  max_branches_use_time = {
    ["1"] = {
      [Player.HistoryTurn] = 1
    },
    ["2"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["ofl__lingce"] = "灵策",
  [":ofl__lingce"] = "每回合各限一次，你可以将一张【奇正相生】当任意普通锦囊牌使用；你可以将一张锦囊牌当【奇正相生】使用。",

  ["#ofl__lingce"] = "灵策：将一张【奇正相生】当任意普通锦囊牌使用；或将一张锦囊牌当【奇正相生】使用",
}

lingce:addEffect("viewas", {
  pattern = ".|.|.|.|.|trick",
  prompt = "#ofl__lingce",
  interaction = function(self, player)
    local all_names = {}
    if lingce:withinBranchTimesLimit(player, "1", Player.HistoryTurn) then
      all_names = Fk:getAllCardNames("t")
    end
    if lingce:withinBranchTimesLimit(player, "2", Player.HistoryTurn) then
      table.insert(all_names, "raid_and_frontal_attack")
    end
    local names = player:getViewAsCardNames(lingce.name, all_names)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      if self.interaction.data == "raid_and_frontal_attack" then
        return Fk:getCardById(to_select).type == Card.TypeTrick
      else
        return Fk:getCardById(to_select).trueName == "raid_and_frontal_attack"
      end
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcards(cards)
    card.skillName = lingce.name
    return card
  end,
  before_use = function (self, player, use)
    if use.card.name == "raid_and_frontal_attack" then
      player:addSkillBranchUseHistory(lingce.name, "2", 1)
    else
      player:addSkillBranchUseHistory(lingce.name, "1", 1)
    end
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
  enabled_at_nullification = function (self, player, data)
    return lingce:withinBranchTimesLimit(player, "1", Player.HistoryTurn)
  end,
}, { check_skill_limit = true })

return lingce
