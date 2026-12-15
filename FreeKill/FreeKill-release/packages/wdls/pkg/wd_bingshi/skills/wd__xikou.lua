local wd__xikou = fk.CreateSkill {
  name = "wd__xikou"
}

Fk:loadTranslationTable{
  ['wd__xikou'] = '息寇',
  [':wd__xikou'] = '锁定技，其他角色不能弃置或获得你的手牌，你不能获得其他角色的手牌。',
}

wd__xikou:addEffect(fk.BeforeCardsMove, {
  mute = true,
  frequency = Skill.Compulsory,
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(wd__xikou.name) then return false end
    for _, move in ipairs(data) do
      if move.from == player.id and (move.moveReason == fk.ReasonPrey or move.moveReason == fk.ReasonDiscard) and move.proposer ~= player.id then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            event:setCostData(skill, "defensive")
            return true
          end
        end
      end
      if move.from ~= player.id and move.moveReason == fk.ReasonPrey and move.to == player.id then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            event:setCostData(skill, "negative")
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local cost_data = event:getCostData(skill)
    player.room:notifySkillInvoked(player, wd__xikou.name, cost_data)
    for _, move in ipairs(data) do
      if (move.from == player.id and (move.moveReason == fk.ReasonPrey or move.moveReason == fk.ReasonDiscard) and move.proposer ~= player.id) or (move.from ~= player.id and move.moveReason == fk.ReasonPrey and move.to == player.id) then
        local move_info = {}
        for _, info in ipairs(move.moveInfo) do
          local id = info.cardId
          if info.fromArea ~= Card.PlayerHand then
            table.insert(move_info, info)
          end
        end
        move.moveInfo = move_info
      end
    end
  end,
})

return wd__xikou
