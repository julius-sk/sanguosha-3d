
local pingkou = fk.CreateSkill {
  name = "ol_ex__pingkou",
}

Fk:loadTranslationTable{
  ["ol_ex__pingkou"] = "平寇",
  [":ol_ex__pingkou"] = "结束阶段，你可以对至多X名其他角色各造成1点伤害（X为你本回合跳过的阶段数），"..
  "然后可以摸两张牌并执行一个本回合跳过的阶段。",

  ["#ol_ex__pingkou-choose"] = "平寇：你可以对至多%arg名角色各造成1点伤害",
  ["#ol_ex__pingkou-choice"] = "平寇：你可以摸两张牌并执行一个本回合跳过的阶段",

  ["$ol_ex__pingkou1"] = "",
  ["$ol_ex__pingkou2"] = "",
}

pingkou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(pingkou.name) and player.phase == Player.Finish then
      local turn_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if turn_event then
        return table.find(turn_event.data.phase_table, function(phase)
          return phase.who == player and phase.skipped
        end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
    if turn_event == nil then return end
    local n = #table.filter(turn_event.data.phase_table, function(phase)
      return phase.who == player and phase.skipped
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = n,
      targets = room:getOtherPlayers(player, false),
      skill_name = pingkou.name,
      prompt = "#ol_ex__pingkou-choose:::" .. n,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    for _, p in ipairs(tos) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          skillName = pingkou.name,
        }
      end
    end
    if player.dead then return end
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
    if turn_event == nil then return end
    local choices = {}
    for _, phase in ipairs(turn_event.data.phase_table) do
      if phase.who == player and phase.skipped then
        table.insertIfNeed(choices, Util.PhaseStrMapper(phase.phase))
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = pingkou.name,
      prompt = "#ol_ex__pingkou-choice",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      player:drawCards(2, pingkou.name)
      if player.dead then return end
      player:gainAnExtraPhase(Util.PhaseStrMapper(choice), pingkou.name, true)
    end
  end,
})

return pingkou
