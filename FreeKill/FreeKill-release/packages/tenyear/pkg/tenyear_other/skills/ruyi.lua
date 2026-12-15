
local ruyi = fk.CreateSkill {
  name = "ruyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ruyi"] = "如意",
  [":ruyi"] = "锁定技，你始终装备<a href=':jingubang'>【如意金箍棒】</a>，你手牌中的武器牌均视为【杀】。",

  ["$ruyi1"] = "俺老孙来也！",
  ["$ruyi2"] = "吃俺老孙一棒！"
}

ruyi:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player)
    return player:hasSkill(ruyi.name) and card.sub_type == Card.SubtypeWeapon and
      table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number, ruyi.name)
  end,
})

ruyi:addEffect("atkrange", {
  final_func = function (self, player)
    if player:hasSkill(ruyi.name) then
      return Fk:cloneCard("jingubang"):getAttackRange(player)
    end
  end,
})

ruyi:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    if skill.name == "jingubang_skill&" and not Fk.skills[ruyi.name]:isEffectable(from) then
      return true
    end
  end,
})

ruyi:addAcquireEffect(function (self, player, is_start, src)
  player.room:handleAddLoseSkills(player, "jingubang_skill&", nil, false, true)
  player.room:setPlayerMark(player, "jingubang", 3)
end)

ruyi:addLoseEffect(function (self, player, is_death)
  player.room:handleAddLoseSkills(player, "-jingubang_skill&", nil, false, true)
  player.room:setPlayerMark(player, "jingubang", 0)
end)

ruyi:addEffect(fk.AfterCardsMove, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(ruyi.name) and #player:getEquipCards(Card.SubtypeWeapon) > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerEquip then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard.sub_type == Card.SubtypeWeapon then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:moveCardTo(player:getEquipCards(Card.SubtypeWeapon), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile)
  end,
})

return ruyi
