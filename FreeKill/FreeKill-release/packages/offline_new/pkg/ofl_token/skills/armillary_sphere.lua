
local skill = fk.CreateSkill {
  name = "#ofl__armillary_sphere_skill",
  tags = { Skill.Compulsory },
  attached_equip = "ofl__armillary_sphere",
}

skill:addEffect(fk.DetermineDamageInflicted, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    local cards = table.filter(player:getEquipments(Card.SubtypeTreasure), function (id)
      return Fk:getCardById(id).name == skill.attached_equip
    end)
    room:sendLog{
      type = "#DestructCards",
      card = cards,
    }
    room:moveCardTo(cards, Card.Void, nil, fk.ReasonJustMove, skill.name, nil, true)
  end,
})

skill:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player.dead then return end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip and Fk:getCardById(info.cardId).name == skill.attached_equip then
            return Fk.skills[skill.name]:isEffectable(player)
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          local card = Fk:getCardById(info.cardId)
          if info.fromArea == Card.PlayerEquip and card.name == skill.attached_equip then
            n = n + 1
          end
        end
      end
    end
    for _ = 1, n do
      local cards = player:drawCards(2, skill.name)
      if player.dead then return end
      cards = table.filter(cards, function (id)
        return table.contains(player:getCardIds("h"), id)
      end)
      if #cards > 0 then
        player:showCards(cards)
        if player.dead then return end
        if not table.find(cards, function (id)
          return Fk:getCardById(id).type == Card.TypeTrick
        end) then
          player:drawCards(1, skill.name)
        end
      end
    end
  end,
})

return skill
