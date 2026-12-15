-- General: 庞统 (tj125__pangtong)
-- Skill: 鹍浴 (tj125__kunyu)
-- adapted from tenyear/pkg/tenyear_sp/skills/kunyu.lua (GPL-3.0)
local tj125__kunyu = fk.CreateSkill {
  name = "tj125__kunyu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj125__kunyu"] = "鹍浴",
  [":tj125__kunyu"] = "锁定技，你的体力上限始终为1且此技能发动次数最多为8。当你的濒死结算完成后，若你未脱离濒死状态，你将体力回复至1点，当本技能发动次数为4时，你废除你的判定区。",

  ["@tj125__kunyu"] = "鹍浴",
}

tj125__kunyu:addEffect(fk.AskForPeachesDone, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj125__kunyu.name) and player.hp <= 0 and
      player:usedSkillTimes(tj125__kunyu.name, Player.HistoryGame) < 8
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- the use history has already been increased for this invocation
    local times = player:usedSkillTimes(tj125__kunyu.name, Player.HistoryGame)
    room:setPlayerMark(player, "@tj125__kunyu", times)
    if player.hp < 1 then
      room:recover{
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = tj125__kunyu.name,
      }
    end
    if player.dead then return end
    if times == 4 and not player:isJudgeAreaSealed() then
      room:abortPlayerArea(player, { Player.JudgeSlot })
    end
  end,
})

tj125__kunyu:addEffect(fk.BeforeMaxHpChanged, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj125__kunyu.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    data:preventMaxHpChange()
  end,
})

return tj125__kunyu
