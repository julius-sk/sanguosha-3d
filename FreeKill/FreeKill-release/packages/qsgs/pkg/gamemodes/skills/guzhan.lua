local guzhan = fk.CreateSkill {
  name = "impasse_guzhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["impasse_guzhan"] = "孤战",
  [":impasse_guzhan"] = "锁定技，若你未装备武器，你使用【杀】无次数限制。",
}

guzhan:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    if player:hasSkill(guzhan.name) and #player:getEquipCards(Card.SubtypeWeapon) == 0 and
      card and card.trueName == "slash" and scope == Player.HistoryPhase then
      return true
    end
  end,
})

return guzhan
