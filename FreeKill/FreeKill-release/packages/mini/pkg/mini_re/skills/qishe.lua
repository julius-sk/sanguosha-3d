local qishe = fk.CreateSkill {
  name = "mini__qishe",
}

Fk:loadTranslationTable{
  ["mini__qishe"] = "骑射",
  [":mini__qishe"] = "你可以将一张装备牌当【酒】或任意一种【杀】使用；你的手牌上限+X（X为你装备区里的牌数）。",

  ["#mini__qishe"] = "骑射：你可以将一张装备牌当【酒】或任意一种【杀】使用",

  ["$mini__qishe1"] = "太守勿忧，凭此雕弓，取敌足矣！",
  ["$mini__qishe2"] = "吾此箭一发，其定应弦而落！",
}

qishe:addEffect("viewas", {
  prompt = "#mini__qishe",
  anim_type = "offensive",
  pattern = "slash,analeptic",
  handly_pile = true,
  interaction = function(self, player)
    local all_names = table.filter(Fk:getAllCardNames("b"), function (name)
      return Fk:cloneCard(name).trueName == "slash" or name == "analeptic"
    end)
    local names = player:getViewAsCardNames(qishe.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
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
    card.skillName = qishe.name
    return card
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})
qishe:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(qishe.name) then
      return #player:getCardIds("e")
    end
  end,
})

return qishe
