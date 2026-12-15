local skill = fk.CreateSkill {
  name = "#dull_blade_skill",
  tags = { Skill.Compulsory },
  attached_equip = "dull_blade",
}

Fk:loadTranslationTable{
  ["#dull_blade_skill"] = "无锋剑",
}

skill:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    local cards = {}
    for _, id in ipairs(player:getCardIds("he")) do
      if not player:prohibitDiscard(id) and
        not (table.contains(player:getEquipments(Card.SubtypeWeapon), id) and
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
  local real = room:printCard("qinggang_sword", Card.Spade, 6)
  FkTest.runInRoom(function()
    room:handleAddLoseSkills(me, skill.name)
    for _, id in ipairs(me:getCardIds("h")) do
      room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonJustMove, skill.name)
    end
    room:moveCardTo(real.id, Card.PlayerEquip, me, fk.ReasonJustMove, skill.name)
  end)
  -- 装备区里是一张转化为无锋剑的牌
  local blade = Fk:cloneCard(skill.attached_equip)
  blade:addSubcard(real.id)
  FkTest.runInRoom(function()
    me:addVirtualEquip(blade)
  end)

  local eff
  for _, e in ipairs(Fk.skill_skels[skill.name].effects) do
    if e.event == fk.CardUsing then eff = e end
  end
  lu.assertNotNil(eff)
  local slash = Fk:cloneCard("slash")
  FkTest.runInRoom(function()
    eff.use(eff, fk.CardUsing:new(room, me, { card = slash }), me, me, { card = slash })
  end)
  -- 无手牌时不应把转化后的无锋剑自身弃掉
  lu.assertTrue(table.contains(me:getCardIds("e"), real.id))
end)

return skill
