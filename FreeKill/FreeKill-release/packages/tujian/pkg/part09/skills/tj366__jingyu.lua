-- General: 神华佗 (tj366__shenhuatuo) / Skill: 静域
-- adapted from tenyear/pkg/tenyear_sp/skills/jingyu.lua
local jingyu = fk.CreateSkill {
  name = "tj366__jingyu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj366__jingyu"] = "静域",
  [":tj366__jingyu"] = "锁定技，每个技能每轮限一次，有角色发动除“静域”外的技能时，你摸一张牌。",

}

jingyu:addEffect(fk.SkillEffect, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jingyu.name) and target and
      data.skill:isPlayerSkill(target) and data.skill ~= self and target:hasSkill(data.skill:getSkeleton().name, true, true) and
      not table.contains(player:getTableMark("tj366__jingyu_skills-round"), data.skill:getSkeleton().name) and
      player.room.logic:getCurrentEvent():findParent(GameEvent.Round, true) ~= nil
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "tj366__jingyu_skills-round", data.skill:getSkeleton().name)
    player:drawCards(1, jingyu.name)
  end,
})

return jingyu
