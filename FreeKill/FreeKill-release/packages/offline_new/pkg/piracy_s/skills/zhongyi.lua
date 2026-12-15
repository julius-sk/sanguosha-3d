local zhongyi = fk.CreateSkill {
  name = "ofl__zhongyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__zhongyi"] = "忠义",
  [":ofl__zhongyi"] = "锁定技，你的【杀】无距离限制；你使用【杀】造成伤害后，你摸此伤害值张牌。",
}

zhongyi:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhongyi.name) and
      data.card and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(data.damage, zhongyi.name)
  end,
})

zhongyi:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return player:hasSkill(zhongyi.name) and card and card.trueName == "slash"
  end,
})

return zhongyi
