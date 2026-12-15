local skill = fk.CreateSkill {
  name = "#certamen__inferior_horse_skill",
  tags = { Skill.Compulsory },
  attached_equip = "certamen__inferior_horse",
}

Fk:loadTranslationTable{
  ["#certamen__inferior_horse_skill"] = "驽马",
}

skill:addEffect(fk.AfterCardsMove, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player.dead then return end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerEquip then
        for _, info in ipairs(move.moveInfo) do
          if (info.virtualEquip or info.beforeCard or Fk:getCardById(info.cardId)).name == skill.attached_equip then
            return Fk.skills[skill.name]:isEffectable(player)
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerEquip then
        for _, info in ipairs(move.moveInfo) do
          if (info.virtualEquip or info.beforeCard or Fk:getCardById(info.cardId)).name == skill.attached_equip then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    ids = table.filter(player:getCardIds("e"), function (id)
      return not table.contains(ids, id) and not player:prohibitDiscard(id)
    end)
    if #ids > 0 then
      room:throwCard(ids, skill.name, player, player)
    end
  end,
})

skill:addTest(function(room, me)
  local real = room:printCard("jink", Card.Heart, 3)
  FkTest.runInRoom(function()
    room:handleAddLoseSkills(me, skill.name)
  end)
  local eff
  for _, e in ipairs(Fk.skill_skels[skill.name].effects) do
    if e.event == fk.AfterCardsMove then eff = e end
  end
  lu.assertNotNil(eff)
  -- 转化装备进入装备区时，应通过 virtualEquip 识别为驽马
  local vhorse = Fk:cloneCard(skill.attached_equip)
  vhorse:addSubcard(real.id)
  local data = {
    {
      to = me,
      toArea = Card.PlayerEquip,
      moveInfo = { { cardId = real.id, virtualEquip = vhorse } },
    },
  }
  local ok = eff.triggerable(eff, fk.AfterCardsMove:new(room, me, data), me, me, data)
  lu.assertTrue(ok)

  -- 普通牌不触发
  local other = {
    {
      to = me,
      toArea = Card.PlayerEquip,
      moveInfo = { { cardId = real.id, virtualEquip = Fk:cloneCard("qinggang_sword") } },
    },
  }
  lu.assertFalse(not not eff.triggerable(eff, fk.AfterCardsMove:new(room, me, other), me, me, other))
end)

return skill
