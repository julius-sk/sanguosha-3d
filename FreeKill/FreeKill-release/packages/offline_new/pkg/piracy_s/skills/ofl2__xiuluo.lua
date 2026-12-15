local xiuluo = fk.CreateSkill {
  name = "ofl2__xiuluo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl2__xiuluo"] = "修罗",
  [":ofl2__xiuluo"] = "锁定技，你的【桃】/【酒】均视为无次数限制的火/雷【杀】；你造成和受到的伤害均+1。",
}

xiuluo:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, card, player)
    return player:hasSkill(xiuluo.name) and table.contains(player:getCardIds("h"), card.id) and
      (card.trueName == "peach" or card.trueName == "analeptic")
  end,
  view_as = function(self, player, card)
    local c
    if card.trueName == "peach" then
      c = Fk:cloneCard("fire__slash", card.suit, card.number)
    elseif card.trueName == "analeptic" then
      c = Fk:cloneCard("thunder__slash", card.suit, card.number)
    end
    c.skillName = xiuluo.name
    return c
  end,
})

xiuluo:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, xiuluo.name)
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

xiuluo:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, xiuluo.name)
  end,
})

xiuluo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

xiuluo:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return xiuluo
