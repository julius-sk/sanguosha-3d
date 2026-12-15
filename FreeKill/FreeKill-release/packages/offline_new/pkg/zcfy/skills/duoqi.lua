
local duoqi = fk.CreateSkill{
  name = "sxfy__duoqi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["sxfy__duoqi"] = "夺炁",
  [":sxfy__duoqi"] = "锁定技，游戏开始时，你执行一个额外的出牌阶段。",
}

duoqi:addEffect(fk.GameStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(duoqi.name)
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraTurn(true, duoqi.name, { Player.Play })
  end,
})

return duoqi
