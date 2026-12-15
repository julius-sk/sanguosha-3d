
local chengrui = fk.CreateSkill {
  name = "ofl__chengrui",
}

Fk:loadTranslationTable{
  ["ofl__chengrui"] = "骋锐",
  [":ofl__chengrui"] = "一名角色的回合结束时，你可以执行以下项至多X次：1.视为使用一张【决斗】；2.摸一张牌（X为上个出牌阶段体力值变化过的角色数）。",

  ["#ofl__chengrui-invoke"] = "骋锐：你可以视为使用【决斗】或摸一张牌（还剩%arg次）",

}

chengrui:addAuxActiveSkill("#ofl__chengrui_active", {
  card_num = 0,
  interaction = UI.OptionBox { options = { "duel", "draw1" }, direct_send = true },
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    local c = Fk:cloneCard("duel", nil, nil, chengrui.name)
    return c:getSkill(player):targetFilter(player, to_select, selected, {}, c)
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_targets > 0 then
      return { "duel" }
    else
      return { "draw1" }
    end
  end,
})

chengrui:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(chengrui.name) then
      local phase_event = player.room.logic:getEventsByRule(GameEvent.Phase, 1, function (e)
        return e.data.phase == Player.Play
      end, 0, Player.HistoryGame)
      if phase_event then
        return #phase_event[1]:searchEvents(GameEvent.ChangeHp, 1, Util.TrueFunc) > 0
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    local phase_event = room.logic:getEventsByRule(GameEvent.Phase, 1, function (e)
      return e.data.phase == Player.Play
    end, 0, Player.HistoryGame)
    if #phase_event == 0 then return end
    phase_event[1]:searchEvents(GameEvent.ChangeHp, 1, function (e)
      table.insertIfNeed(targets, e.data.who)
    end)
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl__chengrui_active",
      prompt = "#ofl__chengrui-invoke:::"..#targets,
    })
    if success and dat then
      room:sortByAction(dat.targets)
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction, n = #targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).n
    local choice = event:getCostData(self).choice
    local tos = event:getCostData(self).tos or {}
    while n > 0 and not player.dead do
      if choice == "duel" then
        room:useVirtualCard("duel", nil, player, tos, chengrui.name)
      else
        player:drawCards(1, chengrui.name)
      end
      n = n - 1
      if n > 0 and not player.dead then
        local success, dat = room:askToUseActiveSkill(player, {
          skill_name = "#ofl__chengrui_active",
          prompt = "#ofl__chengrui-invoke:::"..n,
        })
        if success and dat then
          room:sortByAction(dat.targets)
          tos = dat.targets
          choice = dat.interaction
        else
          return
        end
      end
    end
  end,
})

return chengrui
