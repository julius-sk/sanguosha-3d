
local guanchao = fk.CreateSkill {
  name = "ty_m__guanchao",
}

Fk:loadTranslationTable{
  ["ty_m__guanchao"] = "观潮",
  [":ty_m__guanchao"] = "出牌阶段开始时，你可以选择一项直到回合结束："..
  "1.当你使用牌时，若此牌是你本回合使用的牌中点数最大的，则你摸一张牌；"..
  "2.当你使用牌时，若此牌是你本回合使用的牌中点数最小的，则你摸一张牌。",

  ["#ty_m__guanchao-invoke"] = "观潮：选择一项，若你本回合使用牌点数是本回合最大/最小的，则摸一张牌",
  ["ty_m__guanchao_large"] = "最大",
  ["ty_m__guanchao_small"] = "最小",
  ["@ty_m__guanchao-turn"] = "观潮",

  ["$ty_m__guanchao1"] = "朝夕之间，可知所进退。",
  ["$ty_m__guanchao2"] = "月盈，潮起晨暮也；月亏，潮起日半也。",
}

guanchao:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guanchao.name) and player.phase == Player.Play
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "ty_m__guanchao_large", "ty_m__guanchao_small" },
      skill_name = guanchao.name,
      prompt = "#ty_m__guanchao-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@ty_m__guanchao-turn", event:getCostData(self).choice)
  end,
})

guanchao:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(guanchao.name) and
      player:getMark("@ty_m__guanchao-turn") ~= 0 then
      return #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        if e.data.from == player then
          if player:getMark("@ty_m__guanchao-turn") == "ty_m__guanchao_large" then
            if e.data.card.number > data.card.number then
              return true
            end
          else
            if e.data.card.number < data.card.number then
              return true
            end
          end
        end
      end, Player.HistoryTurn) == 0
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, guanchao.name)
  end,
})

return guanchao
