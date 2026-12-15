local dumou = fk.CreateSkill {
  name = "dumou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["dumou"] = "毒谋",
  [":dumou"] = "锁定技，你的回合内，其他角色的黑色手牌均视为【毒】，你的【毒】均视为【过河拆桥】。",
}

dumou:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, card, player, to_select)
    return player:hasSkill(dumou.name) and Fk:currentRoom().current == player and player.phase ~= Player.NotActive and
      table.contains(player:getCardIds("h"), card.id) and
      card.trueName == "poison"
  end,
  view_as = function(self, player, to_select)
    return Fk:cloneCard("dismantlement", to_select.suit, to_select.number)
  end,
})

dumou:addEffect("filter", {
  card_filter = function(self, card, player, to_select)
    return Fk:currentRoom().current:hasSkill(dumou.name) and Fk:currentRoom().current ~= player and
      Fk:currentRoom().current.phase ~= Player.NotActive and
      table.contains(player:getCardIds("h"), card.id) and
      card.color == Card.Black
  end,
  view_as = function(self, player, to_select)
    return Fk:cloneCard("es__poison", to_select.suit, to_select.number)
  end,
})

return dumou
