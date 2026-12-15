
local zier = fk.CreateSkill{
  name = "zier",
}

Fk:loadTranslationTable{
  ["zier"] = "辎饵",
  [":zier"] = "当一名角色跳过一个阶段后，你可以记录此阶段。每轮限一次，一名角色回合开始时，你可以将其本回合的一个阶段改为你本轮记录的阶段。",

  ["#zier-record"] = "辎饵：是否记录%arg？",
  ["@zier-round"] = "辎饵",
  ["#zier-invoke"] = "辎饵：是否将 %dest 本回合的一个阶段改为%arg？",
}

zier:addEffect(fk.EventPhaseSkipped, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zier.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zier.name,
      prompt = "#zier-record:::"..Util.PhaseStrMapper(data.phase),
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@zier-round", Util.PhaseStrMapper(data.phase))
  end,
})

zier:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zier.name) and
      player:getMark("@zier-round") ~= 0 and player:usedEffectTimes(self.name, Player.HistoryRound) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "phase_start", "phase_judge", "phase_draw", "phase_play", "phase_discard", "phase_finish", "Cancel" },
      skill_name = zier.name,
      prompt = "#zier-invoke::"..target.id..":"..player:getMark("@zier-round"),
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { target }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    player.room:addTableMark(target, "zier-turn", { choice, player:getMark("@zier-round") })
  end,
})

zier:addEffect(fk.EventPhaseChanging, {
  can_refresh = function(self, event, target, player, data)
    return target == player and
      table.find(player:getTableMark("zier-turn"), function (dat)
        return #dat == 2 and Util.PhaseStrMapper(data.phase) == dat[1]
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    local phase_table = {
      [1] = "phase_roundstart",
      [2] = "phase_start",
      [3] = "phase_judge",
      [4] = "phase_draw",
      [5] = "phase_play",
      [6] = "phase_discard",
      [7] = "phase_finish",
      [8] = "phase_notactive",
      [9] = "phase_phasenone",
    }
    for _, dat in ipairs(player:getTableMark("zier-turn")) do
      if Util.PhaseStrMapper(data.phase) == dat[1] then
        data.phase = table.indexOf(phase_table, dat[2])
      end
    end
  end,
})

return zier