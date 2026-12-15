
local lieren = fk.CreateSkill {
  name = "ofl_ex__lieren",
}

Fk:loadTranslationTable{
  ["ofl_ex__lieren"] = "烈刃",
  [":ofl_ex__lieren"] = "当你每回合首次使用【杀】指定唯一目标后，你可以与其拼点，赢的角色于此【杀】结算后将所有手牌当【南蛮入侵】使用。",

  ["#ofl_ex__lieren-invoke"] = "烈刃：你可以与 %dest 点，赢者将所有手牌当【南蛮入侵】使用！",
}

lieren:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(lieren.name) and
      data.card.trueName == "slash" and player:canPindian(data.to) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event then
        local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
          local use = e.data
          return use.from == player and use.card.trueName == "slash" and #use.tos == 1
        end, Player.HistoryTurn)
        return use_events[1].id == use_event.id
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
        skill_name = lieren.name,
        prompt = "#ofl_ex__lieren-invoke::" .. data.to.id,
      }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pindian = player:pindian({ data.to }, lieren.name)
    if pindian.results[data.to].winner then
      data.extra_data = data.extra_data or {}
      data.extra_data.ofl_ex__lieren = pindian.results[data.to].winner
    end
  end,
})

lieren:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return data.extra_data and data.extra_data.ofl_ex__lieren == player and not player:isKongcheng() and
      #player:getViewAsCardNames(lieren.name, { "savage_assault" }, player:getCardIds("h")) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = Fk:cloneCard("savage_assault")
    card.skillName = lieren.name
    card:addSubcards(player:getCardIds("h"))
    room:useVirtualCard("savage_assault", player:getCardIds("h"), player, card:getDefaultTarget(player), lieren.name)
  end,
})

return lieren
