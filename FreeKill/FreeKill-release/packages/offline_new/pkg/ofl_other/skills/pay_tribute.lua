local pay_tribute = fk.CreateSkill({
  name = "pay_tribute",
})

Fk:loadTranslationTable{
  ["pay_tribute"] = "Pay Tribute",
  [":pay_tribute"] = "When you target a character with [Attack], that character may give you 1 card from their hand to "..
  "prevent the [Attack]'s effects on them.",

  ["#pay_tribute-invoke"] = "Pay Tribute: You may give %src 1 card to prevent %arg 's effects",
}

pay_tribute:addEffect(fk.TargetSpecified, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(pay_tribute.name) and data.card.trueName == "slash" and
      not data.to:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(data.to, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = pay_tribute.name,
      prompt = "#pay_tribute-invoke:"..player.id.."::"..data.card:toLogString(),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, player, fk.ReasonGive, pay_tribute.name, nil, false, data.to)
    data:setNullified(data.to)
  end,
})

return pay_tribute
