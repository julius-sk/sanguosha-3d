
local yanzheng = fk.CreateSkill{
  name = "mini__yanzhengs",
}

Fk:loadTranslationTable{
  ["mini__yanzhengs"] = "言正",
  [":mini__yanzhengs"] = "摸牌阶段，你可以改为与一名其他角色各摸三张牌。" ..
  "若如此做，直到你的下回合开始，你或其下次造成伤害后，你弃置伤害来源区域内的一张牌。",

  ["#mini__yanzhengs-choose"] = "言正：改为与一名其他角色各摸三张牌，你或其下次造成伤害后弃置伤害来源区域内一张牌",
  ["#mini__yanzhengs-discard"] = "言正：弃置 %dest 一张牌",
  ["@mini__yanzhengs_oversee"] = "言正",

  ["$mini__yanzhengs1"] = "代君不可以不戚，主国不可以不惧。",
  ["$mini__yanzhengs2"] = "太子主国社稷，宜戚而喜，其不昌乎？",
}

yanzheng:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(self.name) and player.phase == Player.Draw and
      #player.room:getOtherPlayers(player, false) > 0 and not data.phase_end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mini__yanzhengs-choose",
      skill_name = yanzheng.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    data.phase_end = true
    local to = event:getCostData(self).tos[1] ---@type ServerPlayer
    player:drawCards(3, yanzheng.name)
    if to:isAlive() then
      to:drawCards(3, yanzheng.name)
    end
    if player:isAlive() then
      room:addTableMark(player, "@mini__yanzhengs_oversee", to.general)
      room:addTableMark(player, "_mini__yanzhengs_oversee", to.id)
    end
  end
})

yanzheng:addEffect(fk.Damage, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    local markedTargets = player:getTableMark("_mini__yanzhengs_oversee")
    return #markedTargets > 0 and
      target and target:isAlive() and player:isAlive() and
      (target == player or table.contains(markedTargets, target.id)) and 
      not target:isAllNude() and
      player:getMark("_mini__yanzhengs_triggered_"..target.id) == 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards
    if target == player then
      cards = table.filter(player:getCardIds("hej"), function (id)
        return not player:prohibitDiscard(id)
      end)
      if #cards == 0 then return end
      cards = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = self.name,
        pattern = tostring(Exppattern{ id = cards }),
        cancelable = false,
        prompt = "#mini__yanzhengs-discard::" .. target.id,
        expand_pile = player:getCardIds("j"),
      })
    else
      cards = room:askToChooseCard(player, {
        target = target,
        flag = "hej",
        skill_name = self.name,
        prompt = "#mini__yanzhengs-discard::" .. target.id
      })
    end
    room:throwCard(cards, self.name, target, player)
    room:setPlayerMark(player, "_mini__yanzhengs_triggered_"..target.id, 1)
  end
})

local yanzhengClear = function (player)
  local room = player.room
  local markedTargets = player:getTableMark("_mini__yanzhengs_oversee")
  room:setPlayerMark(player, "@mini__yanzhengs_oversee", 0)
  room:setPlayerMark(player, "_mini__yanzhengs_oversee", 0)
  for _, targetId in ipairs(markedTargets) do
    room:setPlayerMark(player, "_mini__yanzhengs_triggered_"..targetId, 0)
  end
end
yanzheng:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("_mini__yanzhengs_oversee") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    yanzhengClear(player)
  end
})

yanzheng:addLoseEffect(function (self, player, is_death)
  yanzhengClear(player)
end)

return yanzheng
