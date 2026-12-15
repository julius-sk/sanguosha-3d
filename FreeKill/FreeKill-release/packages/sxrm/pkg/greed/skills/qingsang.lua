
local qingsang = fk.CreateSkill({
  name = "qingsang",
})

Fk:loadTranslationTable{
  ["qingsang"] = "请丧",
  [":qingsang"] = "结束阶段，你可以令一名其他角色视为对你指定的角色使用一张【决斗】，每当目标打出【杀】响应时，此【决斗】对使用者伤害+1。",

  ["#qingsang-choose"] = "请丧：令一名其他角色视为对另一名角色使用【决斗】",
}

qingsang:addAuxActiveSkill("#qingsang_active", {
  card_num = 0,
  target_num = 2,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    local card = Fk:cloneCard("duel", nil, nil, qingsang.name)
    if #selected == 0 then
      return to_select ~= player and to_select:canUse(card)
    elseif #selected == 1 then
      return selected[1]:canUseTo(card, to_select)
    end
  end,
  target_tip = function(self, _, to_select, selected, _, _, selectable, _)
    if not selectable then return end
    if #selected == 0 or (#selected > 0 and selected[1] == to_select) then
      return "use_from"
    else
      return "use_to"
    end
  end,
})

qingsang:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingsang.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#qingsang_active",
      prompt = "#qingsang-choose",
    })
    if success and dat then
      event:setCostData(self, { tos = { dat.targets[1] }, extra_data = { dat.targets[2] } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = event:getCostData(self).tos[1]
    local victim = event:getCostData(self).extra_data
    room:useVirtualCard("duel", nil, from, victim, qingsang.name)
  end,
})

qingsang:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if target == player and data.card and table.contains(data.card.skillNames, qingsang.name) then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      if effect_event and effect_event.data.card == data.card then
        local n = #effect_event:searchEvents(GameEvent.RespondCard, 999, function (e)
          return e.data.from == effect_event.data.to and e.data.card.trueName == "slash" and
            e.data.responseToEvent and e.data.responseToEvent == effect_event.data
        end)
        if n > 0 then
          event:setCostData(self, { extra_data = n })
          return true
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(event:getCostData(self).extra_data)
  end,
})

return qingsang
