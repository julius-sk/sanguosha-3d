local shashen = fk.CreateSkill {
  name = "ofl__shashen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ofl__shashen"] = "杀神",
  [":ofl__shashen"] = "锁定技，当你令一名其他角色进入濒死状态时，其立即死亡，你于本回合后执行一个额外回合。",
}

shashen:addEffect(fk.EnterDying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shashen.name) and data.damage and data.damage.from == player and target ~= player
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraTurn(true, shashen.name)
    player.room:killPlayer({
      who = target,
      killer = player,
    })
  end,
})

return shashen
