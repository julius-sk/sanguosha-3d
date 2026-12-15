
local wuyanl = fk.CreateSkill {
  name = "wuyanl",
  related_skills = { "sx__wuqian", "sx__shenfen" }
}

Fk:loadTranslationTable{
  ["wuyanl"] = "无厌",
  [":wuyanl"] = "游戏开始时，你获得〖无前〗〖神愤〗和至多五个<a href='wuyanl_skills'>由你选择的不同限定技</a>；"..
  "然后你将获得的所有限定技改为“每轮限一次”并减等量体力上限。",

  ["wuyanl_skills"] = "<a href=':sx__fencheng'>焚城</a> "..
  "<a href=':sx__yeyan'>业炎</a> "..
  "<a href=':sx__fenwei'>奋威</a> "..
  "<a href=':sx__yongjin'>勇进</a> "..
  "<a href=':sx__luanwu'>乱武</a> "..
  "<a href=':sx__niepan'>涅槃</a> ",

  ["#wuyanl-choice"] = "无厌：获得至多五个改为“每轮限一次”的限定技，你减等量体力上限",
}

local U = require "packages.utility.utility"

wuyanl:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wuyanl.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = { "sx__wuqian", "sx__shenfen" }
    local choices = U.askToChooseSkills(player, {
      skill_name = wuyanl.name,
      prompt = "#wuyanl-choice",
      min_num = 0,
      max_num = math.min(player.maxHp, 5),
      skills = { "sx__fencheng", "sx__yeyan", "sx__fenwei", "sx__yongjin", "sx__luanwu", "sx__niepan" },
    })
    if #choices > 0 then
      table.insertTable(skills, choices)
    end
    room:handleAddLoseSkills(player, skills)
    if #choices > 0 and not player.dead then
      room:changeMaxHp(player, -#choices)
    end
  end,
})

return wuyanl
