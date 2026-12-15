
local baolian = fk.CreateSkill({
  name = "ofl_qg__baolian",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_qg__baolian"] = "暴敛",
  [":ofl_qg__baolian"] = "锁定技，结束阶段，你摸两张牌。",
}

baolian:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baolian.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, baolian.name)
  end,
})

return baolian
