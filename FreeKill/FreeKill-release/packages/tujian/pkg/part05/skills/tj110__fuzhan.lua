-- 谋姜维 (tj110__moujiangwei) / 复盏 (tj110__fuzhan)
-- adapted from tenyear/pkg/tenyear_mou/skills/fuzhan.lua (FreeKill community package, GPL-3.0)

local tj110__fuzhan = fk.CreateSkill {
  name = "tj110__fuzhan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj110__fuzhan"] = "复盏",
  [":tj110__fuzhan"] = "限定技，有角色脱离濒死时，你可回复所有已损失体力值，然后令“绝谋”在回合开始和结束时也可以发动。",

}

tj110__fuzhan:addEffect(fk.AfterDying, {
  can_trigger = function(self, event, target, player, data)
    return target:isAlive() and player:hasSkill(tj110__fuzhan.name) and player:usedSkillTimes(tj110__fuzhan.name, Player.HistoryGame) == 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:recover{
      who = player,
      num = player.maxHp - player.hp,
      recoverBy = player,
      skillName = tj110__fuzhan.name,
    }

    room:setPlayerMark(player, "tj110__juemou_upgrade", 1)
  end
})

tj110__fuzhan:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj110__fuzhan
