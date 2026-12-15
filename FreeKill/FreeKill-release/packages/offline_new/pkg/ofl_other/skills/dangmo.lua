local dangmo = fk.CreateSkill({
  name = "dangmo",
})

Fk:loadTranslationTable{
  ["dangmo"] = "荡魔",
  [":dangmo"] = "当你使用牌结算结束后，若此牌目标与你使用的上一张牌目标不完全相同，你可以对两张牌的重合目标各造成1点伤害。",

  ["#dangmo-choose"] = "荡魔：你可以对这些角色各造成1点伤害（注：请选择至少一名角色发动，伤害目标仍为所有荡魔目标）",
  ["dangmo_target"] = "荡魔目标",
}

dangmo:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    if not (target == player and player:hasSkill(dangmo.name) and #(data.tos or {}) > 0) then
      return false
    end

    local lastUse = player.room.logic:getEventsByRule(
      GameEvent.UseCard,
      1,
      function (e)
        return e.data.from == player and e.data ~= data
      end,
      nil,
      Player.HistoryGame
    )

    if not (#lastUse > 0 and #(lastUse[1].data.tos or {}) > 0) then
      return false
    end

    local lastUseTos = lastUse[1].data.tos
    local sameTargets = {}
    local notAllSame = false
    for _, p in ipairs(lastUseTos) do
      if table.contains(data.tos, p) then
        table.insertIfNeed(sameTargets, p)
      else
        notAllSame = true
      end
    end

    for _, p in ipairs(data.tos) do
      if table.contains(lastUseTos, p) then
        table.insertIfNeed(sameTargets, p)
      else
        notAllSame = true
      end
    end

    if notAllSame and #sameTargets > 0 then
      sameTargets = table.filter(sameTargets, function(p) return p:isAlive() end)
      event:setCostData(self, { targets = sameTargets })
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    local targets = event:getCostData(self).targets
    if #targets == 0 then
      return false
    end

    local tos = player.room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = #targets,
        targets = targets,
        skill_name = dangmo.name,
        prompt = "#dangmo-choose",
        target_tip_name = "#dangmo-tip"
      }
    )

    if #tos > 0 then
      event:setCostData(self, { tos = targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    ---@type ServerPlayer[]
    local targets = event:getCostData(self).tos
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if player:isAlive() and p:isAlive() then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          skillName = dangmo.name,
        }
      end
    end
  end
})

Fk:addTargetTip({
  name = "#dangmo-tip",
  target_tip = function (self, player, to_select, selected, selected_cards, card, selectable)
    return selectable and "dangmo_target" or nil
  end,
})

return dangmo
