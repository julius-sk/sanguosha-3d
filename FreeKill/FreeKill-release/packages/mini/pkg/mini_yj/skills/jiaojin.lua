local jiaojin = fk.CreateSkill{
  name = "mini_ex__jiaojin",
}

Fk:loadTranslationTable{
  ["mini_ex__jiaojin"] = "骄矜",
  [":mini_ex__jiaojin"] = "当你受到其他角色造成的伤害时，你可以弃置一张装备牌，防止此伤害并获得造成伤害的牌。",

  ["#mini_ex__jiaojin-discard"] = "骄矜：你可以弃置一张装备牌，防止此伤害并获得造成伤害的牌",

  ["$mini_ex__jiaojin1"] = "小小异祟，何不识本公主凶名？",
  ["$mini_ex__jiaojin2"] = "本公主在此，自是诸祟皆除，百禄皆进。",
}

jiaojin:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiaojin.name) and
      data.from and data.from ~= player and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = jiaojin.name,
      cancelable = true,
      pattern = ".|.|.|.|.|equip",
      prompt = "#mini_ex__jiaojin-discard",
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, jiaojin.name, player, player)
    data:preventDamage()
    if not player.dead and data.card and room:getCardArea(data.card) == Card.Processing then
      room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, jiaojin.name, nil, true, player)
    end
  end,
})

return jiaojin
