local fengshen = fk.CreateSkill {
  name = "ofl__fengshen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__fengshen"] = "风神",
  [":ofl__fengshen"] = "锁定技，防止你受到的【杀】和【决斗】的伤害。",
}

fengshen:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengshen.name) and
      data.card and table.contains({"slash", "duel"}, data.card.trueName)
  end,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
  end,
})

return fengshen
