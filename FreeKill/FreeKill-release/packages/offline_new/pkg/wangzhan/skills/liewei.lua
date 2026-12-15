
local liewei = fk.CreateSkill {
  name = "wzzz__liewei",
}

Fk:loadTranslationTable{
  ["wzzz__liewei"] = "裂围",
  [":wzzz__liewei"] = "当一名角色进入濒死状态时，你可以摸一张牌（每回合限一次）。当你杀死一名角色后，你可以复原〖挫锐〗或摸两张牌。",

  ["#wzzz__liewei-invoke"] = "裂围：你可以摸一张牌",
  ["wzzz__liewei_cuorui"] = "复原“挫锐”",

  ["$wzzz__liewei1"] = "敌阵已乱，速速突围！",
  ["$wzzz__liewei2"] = "杀你，如同捻死一只蚂蚁！",
}

liewei:addEffect(fk.Deathed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(liewei.name) and data.killer == player
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = { "draw2" }
    if player:usedSkillTimes("wzzz__cuorui", Player.HistoryGame) > 0 then
      table.insert(choices, 1, "wzzz__liewei_cuorui")
    end
    local choice = room:askToChoice(player, {
      skill_name = liewei.name,
      choices = choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice
    if choice == "wzzz__liewei_cuorui" then
      player:setSkillUseHistory("wzzz__cuorui", 0, Player.HistoryGame)
    else
      player:drawCards(2, liewei.name)
    end
  end,
})

liewei:addEffect(fk.EnterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(liewei.name) and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = liewei.name,
      prompt = "#wzzz__liewei-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, liewei.name)
  end,
})

return liewei
