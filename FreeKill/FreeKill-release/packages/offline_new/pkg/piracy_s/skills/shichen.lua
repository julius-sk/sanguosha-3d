
local shichen = fk.CreateSkill{
  name = "ofl__shichen",
  tags = { Skill.Wake },
  related_skills = { "ofl__huaqiang" },
}

Fk:loadTranslationTable{
  ["ofl__shichen"] = "识尘",
  [":ofl__shichen"] = "觉醒技，当你发动〖凤魄〗造成伤害后，你获得等同于此伤害值的“云”标记。"..
  "回合开始时，若“云”标记数不小于3，你移去3枚“云”标记，减1点体力上限，获得〖花枪〗。",

  ["@ofl__shichen"] = "云",
}

shichen:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shichen.name) and
      player:usedSkillTimes(shichen.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:getMark("@ofl__shichen") > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@ofl__shichen", 3)
    room:changeMaxHp(player, -1)
    if not player.dead then
      room:handleAddLoseSkills(player, "ofl__huaqiang")
    end
  end,
})

shichen:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    if target == player and player:hasSkill(shichen.name) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      return use_event and use_event.data.extra_data and use_event.data.extra_data.ofl__fengpo == player
    end
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@ofl__shichen", data.damage)
  end,
})

return shichen
