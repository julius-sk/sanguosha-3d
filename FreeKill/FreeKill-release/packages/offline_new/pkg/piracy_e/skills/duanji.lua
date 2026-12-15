local duanji = fk.CreateSkill{
  name = "ofl__duanji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__duanji"] = "断戟",
  [":ofl__duanji"] = "锁定技，你不能使用武器牌；出牌阶段限一次，你可以将一张装备牌当【决斗】使用。",

  ["#ofl__duanji"] = "断戟：将一张装备牌当【决斗】使用",
}

duanji:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#ofl__duanji",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|equip",
  },
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("duel")
    c.skillName = duanji.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(duanji.name, Player.HistoryPhase) == 0
  end,
  enabled_at_response = Util.FalseFunc,
})

duanji:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:hasSkill(duanji.name) then
      return card and card.sub_type == Card.SubtypeWeapon
    end
  end,
})

return duanji
