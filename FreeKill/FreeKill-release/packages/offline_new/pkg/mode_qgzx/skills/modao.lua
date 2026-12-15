
local baolian = fk.CreateSkill({
  name = "modao",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["modao"] = "魔道",
  [":modao"] = "锁定技，准备阶段，你摸两张牌。",

  ["$modao"] = "魔道影阵，助我法力。",
}

baolian:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baolian.name) and player.phase == Player.Start
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, baolian.name)
  end,
})

return baolian
