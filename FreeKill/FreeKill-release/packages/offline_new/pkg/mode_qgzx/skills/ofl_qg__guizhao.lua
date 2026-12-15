
local guizhao = fk.CreateSkill {
  name = "ofl_qg__guizhao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__guizhao"] = "诡招",
  [":ofl_qg__guizhao"] = "锁定技，你登场时将手牌摸至十张。当你于回合内使用牌时，若此牌类别是你本回合首次使用，则你摸一张牌。",
}

guizhao:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(guizhao.name) and
      data.num < 10
  end,
  on_use = function (self, event, target, player, data)
    data.num = 10
  end,
})

guizhao:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(guizhao.name) and
      player.room:getCurrent() == player then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == player and e.data.card.type == data.card.type
      end, Player.HistoryPhase)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, guizhao.name)
  end,
})

return guizhao
