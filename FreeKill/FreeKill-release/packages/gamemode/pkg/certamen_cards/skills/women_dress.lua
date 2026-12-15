local skill = fk.CreateSkill {
  name = "#certamen__women_dress_skill",
  tags = { Skill.Compulsory },
  attached_equip = "certamen__women_dress",
}

Fk:loadTranslationTable{
  ["#certamen__women_dress_skill"] = "女装",
}

skill:addEffect(fk.AfterCardsMove, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player.dead or not player:isMale() then return end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerEquip then
        for _, info in ipairs(move.moveInfo) do
          local card = info.virtualEquip or info.beforeCard
          if card.name == skill.attached_equip then
            return Fk.skills[skill.name]:isEffectable(player)
          end
        end
      end
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip and info.beforeCard.name == skill.attached_equip then
            return Fk.skills[skill.name]:isEffectable(player)
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local cards = {}
    for _, id in ipairs(player:getCardIds("he")) do
      if not player:prohibitDiscard(id) and
        not (table.contains(player:getEquipments(Card.SubtypeArmor), id) and
        (player:getVirtualEquip(id) or Fk:getCardById(id)).name == skill.attached_equip) then
        table.insert(cards, id)
      end
    end
    player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = skill.name,
      cancelable = false,
      pattern = tostring(Exppattern{ id = cards }),
    })
  end,
})

skill:addTest(function(room, me)
  local p = table.find(room.players, function(x) return x:isMale() end)
  lu.assertNotNil(p)
  local real = room:printCard("jink", Card.Heart, 3)
  FkTest.runInRoom(function()
    room:handleAddLoseSkills(p, skill.name)
  end)
  local eff
  for _, e in ipairs(Fk.skill_skels[skill.name].effects) do
    if e.event == fk.AfterCardsMove then eff = e end
  end
  lu.assertNotNil(eff)

  -- 转化装备进入装备区
  local dress = Fk:cloneCard(skill.attached_equip)
  dress:addSubcard(real.id)
  local enter = {
    {
      to = p,
      toArea = Card.PlayerEquip,
      moveInfo = { { cardId = real.id, virtualEquip = dress } },
    },
  }
  lu.assertTrue(eff.triggerable(eff, fk.AfterCardsMove:new(room, p, enter), p, p, enter))

  -- 转化装备离开装备区
  local leave = {
    {
      from = p,
      toArea = Card.DiscardPile,
      moveInfo = { { cardId = real.id, fromArea = Card.PlayerEquip, beforeCard = dress } },
    },
  }
  lu.assertTrue(eff.triggerable(eff, fk.AfterCardsMove:new(room, p, leave), p, p, leave))

  -- 其它装备不触发
  local other = {
    {
      from = p,
      toArea = Card.DiscardPile,
      moveInfo = { { cardId = real.id, fromArea = Card.PlayerEquip, beforeCard = Fk:cloneCard("qinggang_sword") } },
    },
  }
  lu.assertFalse(not not eff.triggerable(eff, fk.AfterCardsMove:new(room, p, other), p, p, other))
end)

return skill
