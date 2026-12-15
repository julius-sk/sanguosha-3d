-- General: 谋孙坚 (tj199__mousunjian) / Skill: 斩雄 (tj199__zhanxiong)
-- original
local zhanxiong = fk.CreateSkill {
  name = "tj199__zhanxiong",
}

Fk:loadTranslationTable{
  ["tj199__zhanxiong"] = "斩雄",
  [":tj199__zhanxiong"] = "当你每回合首次使用【杀】指定唯一角色为目标后，你可以弃置任意张牌并弃置其等量张牌，然后你摸X+1张牌。若如此做，本回合你对其不为首次造成伤害时，伤害值改为比本回合上次对其造成的伤害+1（至多为+X）。（X为你已损失的体力值）",

  ["#tj199__zhanxiong-invoke"] = "斩雄：你可以弃置任意张牌并弃置 %dest 等量张牌，然后摸%arg张牌",
  ["@@tj199__zhanxiong-turn"] = "斩雄",
}

zhanxiong:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zhanxiong.name) and data.card.trueName == "slash" and
      data.firstTarget and data:isOnlyTarget(data.to) and not player:isNude() then
      -- must be the first slash you use this turn
      local room = player.room
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event == nil then return false end
      local events = room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == player and e.data.card.trueName == "slash"
      end, Player.HistoryTurn)
      return #events == 1 and events[1].id == use_event.id
    end
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = zhanxiong.name,
      prompt = "#tj199__zhanxiong-invoke::"..data.to.id..":"..(player:getLostHp() + 1),
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { data.to }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    local cards = event:getCostData(self).cards
    room:throwCard(cards, zhanxiong.name, player, player)
    if player.dead then return end
    if not to.dead and not to:isNude() then
      local n = math.min(#cards, #to:getCardIds("he"))
      local ids = room:askToChooseCards(player, {
        target = to,
        min = n,
        max = n,
        flag = "he",
        skill_name = zhanxiong.name,
      })
      if #ids > 0 then
        room:throwCard(ids, zhanxiong.name, to, player)
      end
    end
    if player.dead then return end
    player:drawCards(player:getLostHp() + 1, zhanxiong.name)
    if not player.dead and not to.dead then
      room:addTableMarkIfNeed(player, "tj199__zhanxiong_targets-turn", to.id)
      room:setPlayerMark(to, "@@tj199__zhanxiong-turn", 1)
    end
  end,
})

-- later damage to that player this turn: previous damage + 1 (total bonus over the first damage at most X)
zhanxiong:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and
      table.contains(player:getTableMark("tj199__zhanxiong_targets-turn"), data.to.id) then
      local events = player.room.logic:getActualDamageEvents(999, function (e)
        return e.data.from == player and e.data.to == data.to
      end, Player.HistoryTurn)
      if #events > 0 then
        local first, last = events[1].data.damage, events[1].data.damage
        local first_id, last_id = events[1].id, events[1].id
        for _, e in ipairs(events) do
          if e.id < first_id then first, first_id = e.data.damage, e.id end
          if e.id > last_id then last, last_id = e.data.damage, e.id end
        end
        local new = math.min(last + 1, first + player:getLostHp())
        if new ~= data.damage and new > 0 then
          event:setCostData(self, { num = new })
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(event:getCostData(self).num - data.damage)
  end,
})

-- AI: against an enemy, trade cheap cards 1:1 (never peach / 闪), at most X+1 of them, since I draw X+1 back
zhanxiong:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or -1)
    if not (to and ai:isEnemy(to)) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local name = Fk:getCardById(id).trueName
      return name ~= "peach" and name ~= "jink"
    end)
    ai:sortCards(cards, "keep_value")
    local n = math.min(#cards, #to:getCardIds("he"), ai.player:getLostHp() + 1)
    if n == 0 then return {}, 0 end
    return table.slice(cards, 1, n + 1), 1
  end,
})

return zhanxiong
