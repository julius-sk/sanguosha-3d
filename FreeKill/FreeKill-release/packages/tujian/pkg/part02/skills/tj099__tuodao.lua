-- General: 界关羽 (tj099__jieguanyu) / Skill: 拖刀 (tj099__tuodao)
-- original
local tj099__tuodao = fk.CreateSkill {
  name = "tj099__tuodao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj099__tuodao"] = "拖刀",
  [":tj099__tuodao"] = "锁定技，你的♦【杀】伤害+1，♥【杀】不计次数。你抵消一张牌后，获得之。",
}

-- diamond slash: damage +1
tj099__tuodao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj099__tuodao.name) and
      data.card.trueName == "slash" and data.card.suit == Card.Diamond
  end,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

-- heart slash: not counted in the usage limit
tj099__tuodao:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj099__tuodao.name) and
      data.card.trueName == "slash" and data.card.suit == Card.Heart
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

tj099__tuodao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:hasSkill(tj099__tuodao.name) and
      card.trueName == "slash" and card.suit == Card.Heart
  end,
})

-- after you offset a card (your jink / nullification took effect), obtain the offset card
tj099__tuodao:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj099__tuodao.name) and data.responseToEvent and
      data.responseToEvent.isCancellOut then
      local card = data.responseToEvent.card
      return card and #Card:getIdList(card) > 0 and player.room:getCardArea(card) == Card.Processing
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.responseToEvent.card, true, fk.ReasonJustMove, player, tj099__tuodao.name)
  end,
})

return tj099__tuodao
