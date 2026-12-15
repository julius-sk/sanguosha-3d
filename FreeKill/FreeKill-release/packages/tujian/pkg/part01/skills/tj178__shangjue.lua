-- General: tj178__wenyuan (文鸳)  Skill: tj178__shangjue (殇决)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shangjue.lua (GPL-3.0)
local shangjue = fk.CreateSkill {
  name = "tj178__shangjue",
  related_skills = { "tj178__kunli" },
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["tj178__shangjue"] = "殇决",
  [":tj178__shangjue"] = "觉醒技，当你进入濒死状态时，你将体力回复至1点，加1点体力上限，然后获得“困励”并将“铿锵”描述中的“每回合限一次”改为“每回合限两次”。",
}

shangjue:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shangjue.name) and
      player:usedSkillTimes(shangjue.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player.dying
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.hp < 1 then
      room:recover{
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = shangjue.name,
      }
    end
    if not player.dead then
      room:changeMaxHp(player, 1)
    end
    if not player.dead then
      room:setPlayerMark(player, "tj178__kengqiang_twice", 1)
      room:handleAddLoseSkills(player, "tj178__kunli")
    end
  end,
})

return shangjue
