local skill = fk.CreateSkill {
  name = "#ofl__horsewhip_skill",
  tags = { Skill.Compulsory },
  attached_equip = "ofl__horsewhip",
}

Fk:loadTranslationTable{
  ["#ofl__horsewhip_skill"] = "马鞭",
  ["#ofl__horsewhip-invoke"] = "是否减1点体力上限，防止失去 %arg？",
  ["#ofl__horsewhip_both-invoke"] = "是否减1点体力上限，防止失去马鞭和坐骑牌？",
}

skill:addEffect(fk.BeforeCardsMove, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(skill.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip then
              local card = Fk:getCardById(info.cardId)
              if #player:getAvailableEquipSlots(card.sub_type) > 0 and
                (card.name == skill.attached_equip or
                card.sub_type == Card.SubtypeDefensiveRide or
                card.sub_type == Card.SubtypeOffensiveRide) then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    local namesPrompt = {}
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip then
            local card = Fk:getCardById(info.cardId)
            if #player:getAvailableEquipSlots(card.sub_type) > 0 and
              (card.name == skill.attached_equip or
              card.sub_type == Card.SubtypeDefensiveRide or
              card.sub_type == Card.SubtypeOffensiveRide)
            then
              if card.name == skill.attached_equip then
                table.insertIfNeed(namesPrompt, card.name)
              else
                table.insertIfNeed(namesPrompt, "equip_horse")
              end

              table.insert(ids, info.cardId)
            end
          end
        end
      end
    end

    local prompt = "#ofl__horsewhip-invoke"
    if #namesPrompt > 1 then
      prompt = "#ofl__horsewhip_both-invoke"
    else
      prompt = prompt .. ":::" .. namesPrompt[1]
    end

    if room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = prompt,
    }) then
      room:changeMaxHp(player, -1)
      if player.dead then return end
      if #ids > 0 then
        room:cancelMove(data, ids)
      end
    end
  end,
})

return skill