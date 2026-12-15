-- General: 花鬘 (tj151__huaman) / Skill: 蛮裔 (tj151__manyi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/manyi.lua (FreeKill community package, GPL-3.0)
local tj151__manyi = fk.CreateSkill {
  name = "tj151__manyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj151__manyi"] = "蛮裔",
  [":tj151__manyi"] = "锁定技，【南蛮入侵】对你无效。",

}

tj151__manyi:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj151__manyi.name) and data.card.trueName == "savage_assault" and data.to == player
  end,
  on_use = function (self, event, target, player, data)
    data:setNullified(player)
  end,
})

return tj151__manyi
