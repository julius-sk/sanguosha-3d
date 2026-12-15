local jueying = fk.CreateSkill{
  name = "horse__jueying",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["horse__jueying"] = "玨颖",
  [":horse__jueying"] = "锁定技，你视为装备着【绝影】；当你受到伤害后，摸一张牌；每回合限一次，你可以令此技能本回合失效，视为使用一张基本牌。",

  ["#horse__jueying"] = "玨颖：令此技能本回合失效，视为使用一张基本牌",
}

jueying:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#horse__jueying",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(jueying.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if self.interaction.data == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = jueying.name
    return card
  end,
  before_use = function (self, player, use)
    player.room:invalidateSkill(player, jueying.name, "-turn")
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(jueying.name, Player.HistoryTurn) == 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:usedSkillTimes(jueying.name, Player.HistoryTurn) == 0 and
      #player:getViewAsCardNames(jueying.name, Fk:getAllCardNames("b")) > 0
  end,
})

jueying:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function (self, event, target, player, data)
    player:drawCards(1, jueying.name)
  end,
})

jueying:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(jueying.name) then
      return 1
    end
  end,
})

return jueying
