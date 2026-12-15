
local jueyan = fk.CreateSkill {
  name = "ofl_ex__jueyan",
}

Fk:loadTranslationTable{
  ["ofl_ex__jueyan"] = "决堰",
  [":ofl_ex__jueyan"] = "回合开始时，你可以废除一个装备栏，令你本回合第X个阶段改为出牌阶段（X为你废除的装备栏数）。",

  ["#ofl_ex__jueyan-invoke"] = "决堰：你可以废除一个装备栏，将第%arg个阶段改为出牌阶段",
}

jueyan:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jueyan.name) and
      #player:getAvailableEquipSlots() > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local n = 1 + #table.filter(player.sealedSlots, function (slot)
      return slot ~= Player.JudgeSlot and slot ~= Player.HandSlot
    end)
    local choice = room:askToChoice(player, {
      choices = player:getAvailableEquipSlots(),
      skill_name = jueyan.name,
      prompt = "#ofl_ex__jueyan-invoke:::"..n,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:abortPlayerArea(player, event:getCostData(self).choice)
    if not player.dead then
      local n = #table.filter(player.sealedSlots, function (slot)
        return slot ~= Player.JudgeSlot and slot ~= Player.HandSlot
      end)
      room:setPlayerMark(player, "ofl_ex__jueyan-turn", n)
    end
  end,
})

jueyan:addEffect(fk.EventPhaseChanging, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("ofl_ex__jueyan-turn") > 0 and
      (data.phase >= Player.Start and data.phase <= Player.Finish)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:removePlayerMark(player, "ofl_ex__jueyan-turn", 1)
    if player:getMark("ofl_ex__jueyan-turn") == 0 then
      data.phase = Player.Play
    end
  end,
})

return jueyan
