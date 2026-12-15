
local poyu = fk.CreateSkill {
  name = "ofl__poyu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__poyu"] = "破御",
  [":ofl__poyu"] = "锁定技，当防具和防御坐骑进入你的装备区时，改为弃置此牌，并令你使用伤害牌永久获得一个"..
  "<a href='ofl__poyu_effects'>“吴六剑”效果</a>。",

  ["#ofl__poyu-choice"] = "破御：获得%arg个“吴六剑”效果",
  ["ofl__poyu_effects"] = "白虹：伤害基数值改为2；<br>青冥：可以额外指定一个目标；<br>辟邪：无视防具；<br>"..
  "紫电：不可响应；<br>百里：额外结算一次；<br>流星：无次数限制。",
  ["#ofl__poyu-choose"] = "你可以为%arg额外指定一个目标",
}

poyu:addEffect(fk.BeforeCardsMove, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(poyu.name) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerEquip then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard.sub_type == Card.SubtypeArmor or info.beforeCard.sub_type == Card.SubtypeDefensiveRide then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    local new_data = {}
    for _, dat in ipairs(data) do
      local new_move = {}
      if #dat.moveInfo > 0 then
        local orig_info, new_info, destruct_ids = {}, {}, {}
        for i = 1, #dat.moveInfo do
          local info = dat.moveInfo[i]
          if room:getCardArea(info.cardId) == info.fromArea and room:getCardOwner(info.cardId) == dat.from then
            if dat.to == player and dat.toArea == Card.PlayerEquip then
              local card = Fk:getCardById(info.cardId)
              local will_destruct = card.sub_type == Card.SubtypeArmor or card.sub_type == Card.SubtypeDefensiveRide
              if will_destruct then
                table.insert(destruct_ids, info.cardId)
                table.insert(new_info, info)
              else
                table.insert(orig_info, info)
              end
            else
              table.insert(orig_info, info)
            end
          end
        end
        dat.moveInfo = orig_info
        if #new_info > 0 then
          n = n + #new_info
          new_move = { ---@type MoveCardsDataSpec
            moveInfo = new_info,
            from = dat.from,
            to = nil,
            toArea = Card.DiscardPile,
            moveReason = fk.ReasonDiscard,
            proposer = dat.proposer,
            skillName = dat.skillName,
            moveVisible = true,
          }
        end
      end
      if next(new_move) then
        table.insert(new_data, new_move)
      end
    end
    if next(new_data) then
      table.insertTable(data, new_data)
    end
    for i = #data, 1, -1 do
      local dat = data[i]
      if #dat.moveInfo == 0 then
        table.remove(data, i)
      end
    end
    if n > 0 then
      local all_choices = { "quanyu_baihong", "quanyu_qingming", "quanyu_bixie", "quanyu_zidian", "quanyu_baili", "quanyu_liuxing" }
      local choices = table.filter(all_choices, function(choice)
        return not table.contains(player:getTableMark(poyu.name), choice)
      end)
      if #choices > 0 then
        choices = room:askToChoices(player, {
          choices = choices,
          min_num = n,
          max_num = n,
          skill_name = poyu.name,
          prompt = "#ofl__poyu-choice:::"..n,
          cancelable = false,
        })
        local mark = player:getTableMark(poyu.name)
        table.insertTable(mark, choices)
        room:setPlayerMark(player, poyu.name, mark)
      end
    end
  end,
})

poyu:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.is_damage_card and player:getMark(poyu.name) ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local choices = player:getTableMark(poyu.name)
    if table.contains(choices, "quanyu_baihong") then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
    if table.contains(choices, "quanyu_zidian") then
      data:setDisresponsive()
    end
    if table.contains(choices, "quanyu_baili") then
      data.additionalEffect = (data.additionalEffect or 0) + 1
    end
    if table.contains(choices, "quanyu_liuxing") then
      data.extraUse = true
    end
  end,
})

poyu:addEffect(fk.AfterCardTargetDeclared, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and not player.dead and
      table.contains(player:getTableMark(poyu.name), "quanyu_qingming") and
      data.card.is_damage_card and #data:getExtraTargets() > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = data:getExtraTargets(),
      skill_name = poyu.name,
      prompt = "#ofl__poyu-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      data:addTarget(to[1])
    end
  end,
})

poyu:addEffect(fk.TargetSpecified, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.is_damage_card and
      table.contains(player:getTableMark(poyu.name), "quanyu_bixie")
  end,
  on_refresh = function (self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})

return poyu