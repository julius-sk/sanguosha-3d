
local baiyin = fk.CreateSkill {
  name = "ofl__baiyin",
  tags = { Skill.Compulsory },
  related_skills = { "wansha", "ex__zhiheng", "ex__guicai", "fangzhu", "ex__jizhi" },
}

Fk:loadTranslationTable{
  ["ofl__baiyin"] = "拜印",
  [":ofl__baiyin"] = "锁定技，若“忍”的数量：不小于2，你拥有〖完杀〗；不小于3，你拥有〖制衡〗；不小于4，你拥有〖鬼才〗；"..
  "不小于5，你拥有〖放逐〗；不小于6，你拥有〖集智〗。",
}

baiyin:addEffect(fk.AfterSkillEffect, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baiyin.name) and
      data.skill:getSkeleton().name == "renjie" and player:getMark("@godsimayi_bear") > 1
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local skills = {}
    for i = 1, 5 do
      if player:getMark("@godsimayi_bear") >= 1 + i then
        table.insert(skills, baiyin.related_skills[i])
      end
    end
    room:handleAddLoseSkills(player, skills, baiyin.name, false, true)
  end,
})

baiyin:addAcquireEffect(function (self, player, is_start, src)
  if player:getMark("@godsimayi_bear") > 1 then
    local room = player.room
    local skills = {}
    for i = 1, 5 do
      if player:getMark("@godsimayi_bear") >= 1 + i then
        table.insert(skills, baiyin.related_skills[i])
      end
    end
    room:handleAddLoseSkills(player, skills, baiyin.name, false, true)
  end
end)

return baiyin
