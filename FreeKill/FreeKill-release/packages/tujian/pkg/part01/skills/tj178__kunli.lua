-- General: tj178__wenyuan (文鸳)  Skill: tj178__kunli (困励)
-- adapted from tenyear/pkg/tenyear_huicui/skills/kunli.lua (GPL-3.0)
local kunli = fk.CreateSkill {
  name = "tj178__kunli",
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["tj178__kunli"] = "困励",
  [":tj178__kunli"] = "觉醒技，当你进入濒死状态时，你将体力回复至2点，加1点体力上限，然后失去“匮饬”。",
}

kunli:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kunli.name) and
      player:usedSkillTimes(kunli.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player.dying
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = math.min(2, player.maxHp)
    if player.hp < n then
      room:recover{
        who = player,
        num = n - player.hp,
        recoverBy = player,
        skillName = kunli.name,
      }
    end
    if not player.dead then
      room:changeMaxHp(player, 1)
    end
    if not player.dead then
      room:handleAddLoseSkills(player, "-tj178__kuichi")
    end
  end,
})

return kunli
