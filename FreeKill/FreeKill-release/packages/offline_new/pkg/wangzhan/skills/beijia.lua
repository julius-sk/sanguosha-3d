
local beijia = fk.CreateSkill {
  name = "wzzz__beijia",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__beijia"] = "悲笳",
  [":wzzz__beijia"] = "锁定技，亮将后，你失去〖陈情〗或〖断肠〗。",

  ["#wzzz__beijia-choice"] = "悲笳：失去其中一个技能",
}

local U = require "packages.utility.utility"

beijia:addEffect(fk.GamePrepared, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(beijia.name) and
      (player:hasSkill("chenqing", true) or player:hasSkill("duanchang", true))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = table.filter({ "chenqing", "duanchang" }, function (s)
      return player:hasSkill(s, true)
    end)
    local choice = U.askToChooseSkills(player, {
      skill_name = beijia.name,
      skills = skills,
      prompt = "#wzzz__beijia-choice",
    })[1]
    room:handleAddLoseSkills(player, "-"..choice)
  end,
})

return beijia
