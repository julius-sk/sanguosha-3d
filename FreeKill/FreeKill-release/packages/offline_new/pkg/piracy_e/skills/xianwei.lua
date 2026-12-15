
local xianwei = fk.CreateSkill{
  name = "ofl__xianwei",
}

Fk:loadTranslationTable{
  ["ofl__xianwei"] = "陷围",
  [":ofl__xianwei"] = "每轮开始时，你可以选择一名其他角色，本轮你与其互相计算距离为1，每回合首次以其为目标的牌结算后，"..
  "攻击范围内包含其的角色可以依次对其使用一张牌。",

  ["#ofl__xianwei-choose"] = "陷围：选择一名角色，本轮你与其相互距离为1，其被使用牌后所有角色可以对其使用一张牌",
  ["#ofl__xianwei-use"] = "陷围：你可以对 %dest 使用一张牌",
  ["@@ofl__xianwei-round"] = "陷围",
}

xianwei:addEffect(fk.RoundStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xianwei.name) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#ofl__xianwei-choose",
      skill_name = xianwei.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMark(to, "@@ofl__xianwei-round", player)
  end,
})

xianwei:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(xianwei.name) then
      for _, p in ipairs(data.tos) do
        if table.contains(p:getTableMark("@@ofl__xianwei-round"), player) then
          local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
            return table.contains(e.data.tos, p)
          end, Player.HistoryTurn)
          return #use_events == 1 and use_events[1].data == data
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(data.tos) do
      if table.contains(p:getTableMark("@@ofl__xianwei-round"), player) then
        local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
          return table.contains(e.data.tos, p)
        end, Player.HistoryTurn)
        if #use_events == 1 and use_events[1].data == data then
          for _, q in ipairs(room:getAlivePlayers()) do
            if not q.dead and q:inMyAttackRange(p) then
              room:askToPlayCard(q, {
                skill_name = xianwei.name,
                pattern = ".",
                prompt = "#ofl__xianwei-use::" .. p.id,
                cancelable = true,
                extra_data = {
                  bypass_times = true,
                  exclusive_targets = { p.id },
                }
              })
              if p.dead then break end
            end
          end
        end
      end
    end
  end,
})

xianwei:addEffect("distance", {
  fixed_func = function (self, from, to, card)
    if table.contains(from:getTableMark("@@ofl__xianwei-round"), to) or
      table.contains(to:getTableMark("@@ofl__xianwei-round"), from) then
      return 1
    end
  end,
})

xianwei:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, p in ipairs(room.alive_players) do
    room:removeTableMark(p, "@@ofl__xianwei-round", player)
  end
end)

return xianwei
