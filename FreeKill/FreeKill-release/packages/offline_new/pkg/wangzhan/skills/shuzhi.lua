
local shuzhi = fk.CreateSkill {
  name = "shuzhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["shuzhi"] = "述志",
  [":shuzhi"] = "锁定技，亮将后，你选择〖奸雄〗和〖清正〗中的一个技能添加限定技标签。",

  ["#shuzhi-choice"] = "述志：选择其中一个技能添加限定技标签",
}

local U = require "packages.utility.utility"

shuzhi:addEffect(fk.GamePrepared, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shuzhi.name) and
      (player:hasSkill("wzzz__jianxiong", true) or player:hasSkill("wzzz__qingzheng", true))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = table.filter({ "wzzz__jianxiong", "wzzz__qingzheng" }, function (s)
      return player:hasSkill(s, true)
    end)
    local choice = U.askToChooseSkills(player, {
      skill_name = shuzhi.name,
      skills = skills,
      prompt = "#shuzhi-choice",
    })
    room:setPlayerMark(player, shuzhi.name, choice[1])
  end,
})

return shuzhi
