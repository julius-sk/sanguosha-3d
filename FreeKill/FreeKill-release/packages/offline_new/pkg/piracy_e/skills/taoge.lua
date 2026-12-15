
local taoge = fk.CreateSkill({
  name = "taoge",
  max_branches_use_time = {
    ["basic"] = {
      [Player.HistoryTurn] = 1
    },
    ["trick"] = {
      [Player.HistoryTurn] = 1
    },
  },
})

Fk:loadTranslationTable{
  ["taoge"] = "韬戈",
  [":taoge"] = "每回合每种类别各限一次，你可以将同类别非装备牌当同类别牌使用。",

  ["#taoge"] = "韬戈：将一张牌当同类别牌使用",
}

taoge:addEffect("viewas", {
  pattern = ".",
  prompt = "#taoge",
  interaction = function(self, player)
    local all_names = {}
    if taoge:withinBranchTimesLimit(player, "basic", Player.HistoryTurn) then
      table.insertTable(all_names, Fk:getAllCardNames("b"))
    end
    if taoge:withinBranchTimesLimit(player, "trick", Player.HistoryTurn) then
      table.insertTable(all_names, Fk:getAllCardNames("td"))
    end
    local names = player:getViewAsCardNames(taoge.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip",
  },
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and self.interaction.data and
      Fk:cloneCard(self.interaction.data).type == Fk:getCardById(to_select).type
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcards(cards)
    card.skillName = taoge.name
    return card
  end,
  before_use = function (self, player, use)
    player:addSkillBranchUseHistory(taoge.name, use.card:getTypeString(), 1)
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 and taoge:withinBranchTimesLimit(player, "trick", Player.HistoryTurn)
  end,
}, { check_skill_limit = true })

return taoge
