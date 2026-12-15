
local qingshic = fk.CreateSkill {
  name = "wzzz__qingshic",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__qingshic"] = "倾世",
  [":wzzz__qingshic"] = "锁定技，亮将后，你失去〖离间〗或〖离魂〗。",

  ["#wzzz__qingshic-choice"] = "倾世：失去其中一个技能",
}

local U = require "packages.utility.utility"

qingshic:addEffect(fk.GamePrepared, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qingshic.name) and
      (player:hasSkill("lijian", true) or player:hasSkill("lihun", true))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = table.filter({ "lijian", "lihun" }, function (s)
      return player:hasSkill(s, true)
    end)
    local choice = U.askToChooseSkills(player, {
      skill_name = qingshic.name,
      skills = skills,
      prompt = "#wzzz__qingshic-choice",
    })[1]
    room:handleAddLoseSkills(player, "-"..choice)
  end,
})

return qingshic
