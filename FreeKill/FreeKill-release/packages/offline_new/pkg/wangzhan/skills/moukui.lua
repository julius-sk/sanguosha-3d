
local moukui = fk.CreateSkill {
  name = "wzzz__moukui",
}

Fk:loadTranslationTable {
  ["wzzz__moukui"] = "谋溃",
  [":wzzz__moukui"] = "当你使用【杀】指定目标后，你可以选择任意项：1.摸一张牌；2.弃置其中一名目标角色的一张牌。"..
  "若你选择了两项，此【杀】被无效或抵消时，你弃置一张牌。",

  ["wzzz__moukui_discard"] = "弃置一名目标角色一张牌",
  ["#wzzz__moukui-choose"] = "谋溃：弃置其中一名目标角色一张牌",

  ["$wzzz__moukui1"] = "你我势不两立必要争个高下，来吧！",
  ["$wzzz__moukui2"] = "明年今日就是你的忌日，呵呵哈哈哈……",
}

moukui:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  audio_index = 1,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moukui.name) and
      data.card.trueName == "slash" and data.firstTarget
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw1" }
    local targets = table.filter(data.use.tos, function (p)
      return not p:isNude()
    end)
    if #targets > 0 then
      table.insert(choices, "wzzz__moukui_discard")
    end
    local choice = room:askToChoices(player, {
      choices = choices,
      min_num = 0,
      max_num = 2,
      skill_name = moukui.name,
      cancelable = true,
    })
    if #choice > 0 then
      if table.contains(choice, "wzzz__moukui_discard") then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = moukui.name,
          prompt = "#wzzz__moukui-choose",
          cancelable = false,
        })
        event:setCostData(self, { tos = to, choice = choice })
        return true
      else
        event:setCostData(self, { choice = choice })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if table.contains(choice, "draw1") then
      player:drawCards(1, moukui.name)
      if player.dead then return end
    end
    if table.contains(choice, "wzzz__moukui_discard") then
      local to = event:getCostData(self).tos[1]
      if not to.dead and not to:isNude() then
        local id = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = moukui.name,
        })
        room:throwCard(id, moukui.name, to, player)
      end
    end
    if #choice == 2 then
      data.extra_data = data.extra_data or {}
      data.extra_data.wzzz__moukui = player
    end
  end,
})

moukui:addEffect(fk.CardUseFinished, {
  anim_type = "negative",
  audio_index = 2,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and data.card.trueName == "slash" and
      data.extra_data and data.extra_data.wzzz__moukui == player and not player:isNude() then
      if table.hasIntersection(data.nullifiedTargets or {}, data.tos) then
        return true
      end
      local use_event = player.room.logic:getCurrentEvent()
      if use_event.interrupted then
        return true
      end
      return #use_event:searchEvents(GameEvent.CardEffect, 1, function (e)
        return e.data.isCancellOut or e.interrupted
      end) > 0
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = moukui.name,
      cancelable = false,
    })
  end,
})

return moukui
