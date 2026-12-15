
local fuyi = fk.CreateSkill{
  name = "fuyi",
}

Fk:loadTranslationTable{
  ["fuyi"] = "拂衣",
  [":fuyi"] = "当你成为【杀】的目标时，你可以为此牌选择一个额外目标并令所有目标摸一张牌，此牌被一名目标抵消后，对其余目标无效。",

  ["#fuyi-choose"] = "拂衣：你可以为此【杀】增加一个目标并令所有目标摸一张牌，被一名目标抵消后，对其余目标无效",
}

fuyi:addEffect(fk.TargetConfirming, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyi.name) and
      data.card.trueName == "slash" and #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = data:getExtraTargets(),
      min_num = 1,
      max_num = 1,
      prompt = "#fuyi-choose",
      skill_name = fuyi.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    data:addTarget(to, nil, true)
    local tos = table.simpleClone(data.use.tos)
    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      if not p.dead then
        p:drawCards(1, fuyi.name)
      end
    end
    data.extra_data = data.extra_data or {}
    data.extra_data.fuyi = true
  end,
})

fuyi:addEffect(fk.CardEffectCancelledOut, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.fuyi and data.isCancellOut
  end,
  on_refresh =function (self, event, target, player, data)
    local room = player.room
    local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if use_event then
      local use = use_event.data
      local tos = table.simpleClone(use.tos)
      table.removeOne(tos, data.to)
      use:setNullified(tos)
    end
  end,
})

return fuyi
