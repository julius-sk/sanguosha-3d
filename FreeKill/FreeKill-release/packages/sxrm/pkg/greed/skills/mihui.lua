
local mihui = fk.CreateSkill{
  name = "mihui",
}

Fk:loadTranslationTable{
  ["mihui"] = "秘会",
  [":mihui"] = "每轮结束时，你可以选择一名男性角色，你先执行一个含三个你选择阶段的额外回合，然后其执行一个含剩余三个阶段的额外回合。",

  ["#mihui-choose"] = "秘会：选择一名男性角色，你执行一个只有三个阶段的额外回合，其执行一个剩余三个阶段的额外回合",
  ["#mihui-choice"] = "秘会：选择你的额外回合的阶段",
}

mihui:addEffect(fk.RoundEnd, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(mihui.name) and
      table.find(player.room:getAlivePlayers(false), function (p)
        return p:isMale()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return p:isMale()
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = mihui.name,
      prompt = "#mihui-choose",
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
    local phases = { "phase_start", "phase_judge", "phase_draw", "phase_play", "phase_discard", "phase_finish" }
    local choices = room:askToChoices(player, {
      choices = phases,
      min_num = 3,
      max_num = 3,
      skill_name = mihui.name,
      prompt = "#mihui-choice",
      cancelable = false,
    })
    local phases1, phases2 = {}, {}
    for _, phase in ipairs(phases)do
      if table.contains(choices, phase) then
        table.insert(phases1, Util.PhaseStrMapper(phase))
      else
        table.insert(phases2, Util.PhaseStrMapper(phase))
      end
    end
    player:gainAnExtraTurn(false, mihui.name, phases1)
    if not to.dead then
      to:gainAnExtraTurn(false, mihui.name, phases2)
    end
  end,
})

return mihui
