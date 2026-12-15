local skill = fk.CreateSkill {
  name = "#huhai_brush_skill",
  attached_equip = "huhai_brush",
}

local spec = {
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = room:askToChoices(player, {
      choices = { "wei", "shu", "wu", "qun" },
      min_num = 4,
      max_num = 4,
      skill_name = skill.name,
      prompt = "#huhai_brush-choice",
      cancelable = true,
    })
    if #choices == 4 then
      event:setCostData(self, { choices = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).choices
    room:setPlayerMark(player, "@huhai_brush", choices)
  end,
}

skill:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(skill.name) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerEquip then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(info.beforeCard:getEquipSkills(player) or {}, Fk.skills[skill.name]) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

skill:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and player.phase == Player.Finish
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

skill:addEffect(fk.DamageCaused, {
  can_trigger = function (self, event, target, player, data)
    if target and player:hasSkill(skill.name) then
      local kingdoms = player:getTableMark("@huhai_brush") or { "wei", "shu", "wu", "qun" }
      local index1, index2 = table.indexOf(kingdoms, target.kingdom), table.indexOf(kingdoms, data.to.kingdom)
      if index1 == -1 or index2 == -1 then return end
      return math.abs(index1 - index2) == 1
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return skill
