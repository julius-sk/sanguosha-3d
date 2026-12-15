-- General: 界张飞 (tj100__jiezhangfei)
-- Skill: 替身 (tj100__tishen)
-- adapted from standard_ex/pkg/general/skills/tishen.lua

local tishen = fk.CreateSkill{
  name = "tj100__tishen",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj100__tishen"] = "替身",
  [":tj100__tishen"] = "限定技，准备阶段，你可以将体力回复至上限，然后摸X张牌（X为你回复的体力值）。",

  ["#tj100__tishen-invoke"] = "替身：你可以回复%arg点体力并摸%arg张牌",
}

tishen:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tishen.name) and player.phase == Player.Start and
      player:isWounded() and player:usedSkillTimes(tishen.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tishen.name,
      prompt = "#tj100__tishen-invoke:::"..(player.maxHp - player.hp),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local hp = player.hp
    room:recover{
      who = player,
      num = player.maxHp - player.hp,
      recoverBy = player,
      skillName = tishen.name,
    }
    -- X = the amount actually recovered
    local n = player.hp - hp
    if not player.dead and n > 0 then
      player:drawCards(n, tishen.name)
    end
  end,
})

-- 限定技：留到损失至少 2 点体力（或只剩 1 点）时再用
tishen:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local p = ai.player
    local n = p.maxHp - p.hp
    return n >= 2 or p.hp <= 1
  end,
})

return tishen
