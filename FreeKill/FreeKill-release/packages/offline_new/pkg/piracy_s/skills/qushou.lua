
local qushou = fk.CreateSkill {
  name = "ofl_evil__qushou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_evil__qushou"] = "取首",
  [":ofl_evil__qushou"] = "锁定技，回合开始时，你执行一个额外的摸牌阶段和出牌阶段。",
}

qushou:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qushou.name)
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraPhase(Player.Play, qushou.name)
    player:gainAnExtraPhase(Player.Draw, qushou.name)
  end,
})

return qushou