local skill = fk.CreateSkill {
  name = "wd_run_skill",
}

skill:addEffect("cardskill", {
  mod_target_filter = Util.TrueFunc,
  can_use = Util.FalseFunc,
  on_use = function(self, room, use)
    if not use.tos or #use.tos == 0 then
      use.tos = { use.from }
    end
  end,
  on_effect = function(self, room, effect)
    local target = effect.to
    if not target.dead and not target:isKongcheng() then
      target:showCards(target:getCardIds("h"))
    end
    local e = room.logic:getCurrentEvent().parent
    while e do
      if e.event == GameEvent.UseCard then
        local use = e.data
        if use.card.name ~= "wd_run" then
          use.nullifiedTargets = use.nullifiedTargets or {}
          table.insertIfNeed(use.nullifiedTargets, target)
          return
        end
      end
      e = e.parent
    end
  end,
})

skill:addEffect(fk.TargetConfirmed, {
  priority = 0.001,
  global = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      table.find(player:getHandlyIds(), function(id)
        return Fk:getCardById(id).trueName == "wd_run"
      end)
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseCard(player, {
      pattern = "wd_run",
      skill_name = "",
      prompt = "#wd_run-use:"..data.from.id.."::"..data.card:toLogString(),
      cancelable = true,
    })
    if use then
      room:useCard(use)
    end
  end,
})

return skill
