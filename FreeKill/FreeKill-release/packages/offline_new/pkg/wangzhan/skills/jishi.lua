
local jishi = fk.CreateSkill {
  name = "wzzz__jishi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__jishi"] = "济世",
  [":wzzz__jishi"] = "锁定技，亮将后，你选择〖除疠〗和〖青囊〗中的一个技能添加限定技标签。",

  ["#wzzz__jishi-choice"] = "济世：选择其中一个技能添加限定技标签",
}

local U = require "packages.utility.utility"

jishi:addEffect(fk.GamePrepared, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jishi.name) and
      (player:hasSkill("wzzz__chuli", true) or player:hasSkill("wzzz__qingnang", true))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = table.filter({ "wzzz__chuli", "wzzz__qingnang" }, function (s)
      return player:hasSkill(s, true)
    end)
    local choice = U.askToChooseSkills(player, {
      skill_name = jishi.name,
      skills = skills,
      prompt = "#wzzz__jishi-choice",
    })
    room:setPlayerMark(player, jishi.name, choice[1])
  end,
})

return jishi
