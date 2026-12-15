
local weidi = fk.CreateSkill {
  name = "wzzz__weidi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__weidi"] = "伪帝",
  [":wzzz__weidi"] = "锁定技，游戏开始时，你选择其中一项：1.你选择获得主公的一个主公技并抽取一张剩余的四象标记；2.你抽取两张剩余的四象标记。",

  ["wzzz__weidi_skill"] = "获得主公一个主公技并抽取一张四象标记",
  ["wzzz__weidi_emblem"] = "抽取两张四象标记",
  ["#wzzz__weidi-skill"] = "伪帝：获得一个主公技",

  ["$wzzz__weidi1"] = "哼，朕施恩惠，你们效力即可！",
  ["$wzzz__weidi2"] = "哼哼哼哼，朕予天下之恩，汝皆可享之。",
}

local U = require "packages.utility.utility"

weidi:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weidi.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      skill_name = weidi.name,
      choices = { "wzzz__weidi_skill", "wzzz__weidi_emblem" },
    })
    local emblems = room:getBanner("WangzhanFourEmblems") or { "qinglong_emblem&", "baihu_emblem&", "zhuque_emblem&", "xuanwu_emblem&" }
    local skills = {}
    if choice == "wzzz__weidi_skill" then
      local lord = room:getLord()
      if lord then
        local lord_skills = table.filter(lord:getSkillNameList(), function (s)
          return Fk.skills[s]:hasTag(Skill.Lord) and not player:hasSkill(s, true)
        end)
        if #lord_skills > 0 then
          local skill = U.askToChooseSkills(player, {
            skill_name = weidi.name,
            skills = lord_skills,
            prompt = "#wzzz__weidi-skill",
          })[1]
          table.insert(skills, skill)
        end
      end
      local skill = room:tableRandomPick(emblems)
      table.removeOne(emblems, skill)
      table.insert(skills, skill)
    else
      skills = room:tableRandomPick(emblems, 2)
      for _, s in ipairs(skills) do
        table.removeOne(emblems, s)
      end
    end
    room:handleAddLoseSkills(player, skills)
    room:setBanner("WangzhanFourEmblems", emblems)
  end,
})

return weidi
