-- General: 夏侯玄 (tj059__xiahouxuan)
-- Skill: 归林 (tj059__guilin)
-- adapted from tenyear/pkg/tenyear_huicui/skills/guilin.lua (GPL-3.0)
local tj059__guilin = fk.CreateSkill{
  name = "tj059__guilin",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj059__guilin"] = "归林",
  [":tj059__guilin"] = "限定技，出牌阶段或当你进入濒死状态时，你可以将体力回复至体力上限，然后失去“议政”并在使用指定自己为目标的牌时也可发动“博玄”。",

  ["#tj059__guilin"] = "归林：是否回复体力至体力上限，失去“议政”、修改“博玄”？",
}

tj059__guilin:addEffect("active", {
  anim_type = "defensive",
  prompt = "#tj059__guilin",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj059__guilin.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    if player:isWounded() then
      room:recover{
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = tj059__guilin.name,
      }
    end
    if not player.dead then
      room:handleAddLoseSkills(player, "-tj059__yizheng")
    end
  end,
})

tj059__guilin:addEffect(fk.EnterDying, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj059__guilin.name) and player.dying and
      player:usedSkillTimes(tj059__guilin.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    Fk.skills[tj059__guilin.name]:onUse(player.room, {
      from = player,
    })
  end,
})

-- AI：濒死时总是发动；出牌阶段已损失体力≥2 才发动（回满，代价是失去“议政”）。
tj059__guilin:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj059__guilin:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.player:getLostHp() >= 2 then return { {}, {} }, 100 * ai.player:getLostHp() end
  end,
})

return tj059__guilin
