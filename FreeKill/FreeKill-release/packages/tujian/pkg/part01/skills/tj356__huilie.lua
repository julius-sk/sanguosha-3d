-- General: tj356__qicaocao (起曹操)  Skill: tj356__huilie (会猎)
-- adapted from jsrg/pkg/beginning/skills/huilie.lua (GPL-3.0)
local tj356__huilie = fk.CreateSkill {
  name = "tj356__huilie",
  tags = { Skill.Wake },
  related_skills = { "tj356__pingrong" },
}

Fk:loadTranslationTable{
  ["tj356__huilie"] = "会猎",
  [":tj356__huilie"] = "觉醒技，准备阶段，若有“猎”的角色数大于2，则你减1点体力上限，然后获得“平戎”和“飞影”。",

}

tj356__huilie:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj356__huilie.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(tj356__huilie.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return #table.filter(player.room.alive_players, function (p)
      return p:getMark("@@tj356__lie") > 0
    end) > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if not player.dead then
      -- "feiying" lives in the shzl (god) package; only granted when that package is loaded
      room:handleAddLoseSkills(player, Fk.skills["feiying"] and "tj356__pingrong|feiying" or "tj356__pingrong")
    end
  end,
})

return tj356__huilie
