-- General: 神姜维 (tj370__shenjiangwei) / Skill: 回天 (tj370__huitian)
-- adapted from mobile/pkg/mobile_shiji/skills/huitian.lua (FreeKill community package, GPL-3.0)
local tj370__huitian = fk.CreateSkill{
  name = "tj370__huitian",
}

Fk:loadTranslationTable{
  ["tj370__huitian"] = "回天",
  [":tj370__huitian"] = "一名体力值大于你的角色的回合结束时，你可摸一张牌并执行一个额外的回合。每轮开始时，若你发动过此技能，你死亡。",

}

tj370__huitian:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  audio_index = { 1, 2 },
  can_trigger = function(self, event, target, player, data)
    return not target.dead and target.hp > player.hp and player:hasSkill(tj370__huitian.name)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj370__huitian.name)
    if not player.dead then
      player:gainAnExtraTurn(true, tj370__huitian.name)
    end
  end,
})

tj370__huitian:addEffect(fk.RoundStart, {
  anim_type = "negative",
  audio_index = { 3, 4 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj370__huitian.name) and player:usedSkillTimes(tj370__huitian.name, Player.HistoryGame) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:killPlayer({ who = player })
  end,
})

-- AI (batch3): the extra turn kills us at the next round start, so only take it at 1 hp with an enemy at <= 2 hp.
tj370__huitian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return ai.player.hp <= 1 and table.find(ai.room:getOtherPlayers(ai.player, false), function(p)
      return ai:isEnemy(p) and p.hp <= 2
    end) ~= nil
  end,
})

return tj370__huitian
