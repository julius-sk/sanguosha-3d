local zhenggong = fk.CreateSkill{
  name = "zhenggong",
}

Fk:loadTranslationTable{
  ["zhenggong"] = "争功",
  [":zhenggong"] = "当你受到伤害后，你可以获得伤害来源装备区里的一张牌并使用之。",

  ["#zhenggong-invoke"] = "争功：你可以获得 %dest 装备区里的一张牌并使用之",
  ["#zhenggong-use"] = "争功：请使用%arg",
}

zhenggong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhenggong.name) and
      data.from and #data.from:getCardIds("e") > 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhenggong.name,
      prompt = "#zhenggong-invoke::"..data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = data.from,
      flag = "e",
      skill_name = zhenggong.name,
    })
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, zhenggong.name, nil, true, player)
    if player.dead then return end
    card = Fk:getCardById(card)
    if card.type == Card.TypeEquip and table.contains(player:getCardIds("h"), card.id) then
      if player:canUseTo(card, player) then
        room:useCard{
          from = player,
          tos = {player},
          card = card,
        }
      else
        room:askToUseRealCard(player, {
          pattern = { card.id },
          skill_name = zhenggong.name,
          prompt = "#zhenggong-use:::"..card:toLogString(),
          cancelable = false,
        })
      end
    end
  end
})

return zhenggong
