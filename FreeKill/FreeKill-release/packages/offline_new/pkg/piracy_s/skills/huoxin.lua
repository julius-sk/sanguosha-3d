
local huoxin = fk.CreateSkill{
  name = "ofl__huoxin",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__huoxin"] = "惑心",
  [":ofl__huoxin"] = "限定技，一名角色回合开始时，你可以将此回合改为由你操控。",

  ["#ofl__huoxin-invoke"] = "惑心：你可以将 %dest 此回合改为由你操控！",
}

huoxin:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(huoxin.name) and
      player:usedSkillTimes(huoxin.name, Player.HistoryGame) == 0 and
      not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = huoxin.name,
      prompt = "#ofl__huoxin-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    if target ~= player then
      player:control(target)
      local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
      if turn_event then
        turn_event:addCleaner(function()
          player:uncontrol(target)
        end)
      end
    end
  end,
})

return huoxin
