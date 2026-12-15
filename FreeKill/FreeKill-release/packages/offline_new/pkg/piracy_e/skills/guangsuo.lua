local guangsuo = fk.CreateSkill {
  name = "mrss__guangsuo",
}

Fk:loadTranslationTable{
  ["mrss__guangsuo"] = "光梭",
  [":mrss__guangsuo"] = "出牌阶段限一次，你可以获得场上一张牌。",

  ["#mrss__guangsuo"] = "光梭：获得场上一张牌",
}

guangsuo:addEffect("active", {
  anim_type = "control",
  prompt = "#mrss__guangsuo",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(guangsuo.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and #to_select:getCardIds("ej") > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = room:askToChooseCard(player, {
      target = target,
      flag = "ej",
      skill_name = guangsuo.name,
    })
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, guangsuo.name, nil, false, player)
  end,
})

return guangsuo
