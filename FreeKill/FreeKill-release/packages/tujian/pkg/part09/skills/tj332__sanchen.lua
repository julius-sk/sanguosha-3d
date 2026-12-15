-- General: 界杜预 (tj332__jieduyu) / Skill: 三陈
-- adapted from mobile/pkg/mobile_shiji/skills/sanchen.lua
local sanchen = fk.CreateSkill {
  name = "tj332__sanchen",
  tags = { Skill.Wake },
  related_skills = { "tj332__miewu" },
}

Fk:loadTranslationTable{
  ["tj332__sanchen"] = "三陈",
  [":tj332__sanchen"] = "觉醒技，每个结束阶段，若你的“武库”标记数为3，你加1点体力上限并回复1点体力，然后获得技能“灭吴”。",

}

sanchen:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(sanchen.name) and target.phase == Player.Finish and
      player:usedSkillTimes(sanchen.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:getMark("@tj332__wuku") == 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    if player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        skillName = sanchen.name,
      }
      if player.dead then return end
    end
    room:handleAddLoseSkills(player, "tj332__miewu")
  end,
})

return sanchen
