local lema = fk.CreateSkill{
  name = "lema",
}

Fk:loadTranslationTable{
  ["lema"] = "乐马",
  [":lema"] = "每回合限一次，当你需使用基本牌时，你可以视为使用之并摸X张牌（X为场上坐骑牌数，至少为1）。",

  ["#lema"] = "乐马：视为使用一张基本牌，然后摸场上坐骑数的牌",
}

lema:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#lema",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(lema.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if self.interaction.data == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = lema.name
    return card
  end,
  after_use = function(self, player, use)
    local room = player.room
    if not player.dead then
      local n = 0
      for _, p in ipairs(room:getAlivePlayers()) do
        n = n + #p:getEquipCards(Card.SubtypeDefensiveRide) + #p:getEquipCards(Card.SubtypeOffensiveRide)
      end
      player:drawCards(math.max(1, n), lema.name)
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(lema.name, Player.HistoryTurn) == 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:usedSkillTimes(lema.name, Player.HistoryTurn) == 0 and
      #player:getViewAsCardNames(lema.name, Fk:getAllCardNames("b")) > 0
  end,
})

return lema
