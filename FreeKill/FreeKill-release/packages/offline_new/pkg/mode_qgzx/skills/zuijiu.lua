
local zuijiu = fk.CreateSkill {
  name = "zuijiu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zuijiu"] = "醉酒",
  [":zuijiu"] = "锁定技，你的【杀】额外造成1点伤害。",
}

zuijiu:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zuijiu.name) and
      data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

return zuijiu
