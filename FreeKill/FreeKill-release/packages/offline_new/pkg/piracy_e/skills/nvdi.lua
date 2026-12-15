
local nvdi = fk.CreateSkill{
  name = "nvdi",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["nvdi"] = "女帝",
  [":nvdi"] = "主公技，锁定技，女性角色摸牌阶段摸牌数+1，每回合首次受到伤害时防止之；"..
  "你对对你使用过伤害牌的角色使用牌无次数限制，且当你使用牌指定其为目标时，其减X点体力上限（X为你与其互相指定为牌的目标的次数之和）。",
}

nvdi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(nvdi.name) and target:isFemale()
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1
  end,
})

nvdi:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(nvdi.name) and target:isFemale() then
      local damage_event = player.room.logic:getEventsOfScope(GameEvent.Damage, 1, function (e)
        return e.data.to == target
      end, Player.HistoryTurn)
      return #damage_event == 1 and damage_event[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

nvdi:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(player:getTableMark(nvdi.name), to)
  end,
})

nvdi:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(nvdi.name) and
      table.contains(player:getTableMark(nvdi.name), data.to)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = 0
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if (use.from == player and table.contains(use.tos, data.to)) or
        (use.from == data.to and table.contains(use.tos, player)) then
        n = n + 1
      end
    end, Player.HistoryGame)
    room:changeMaxHp(data.to, -n)
  end,
})

nvdi:addEffect(fk.TargetConfirmed, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(nvdi.name, true) and data.card.is_damage_card
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, nvdi.name, data.from)
  end,
})

nvdi:addAcquireEffect(function (self, player)
  local room = player.room
  local enemies = {}
  room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
    local use = e.data
    if use.card.is_damage_card and table.contains(use.tos, player) then
      table.insertIfNeed(enemies, use.from)
    end
  end, Player.HistoryGame)
  room:setPlayerMark(player, nvdi.name, enemies)
end)

return nvdi
