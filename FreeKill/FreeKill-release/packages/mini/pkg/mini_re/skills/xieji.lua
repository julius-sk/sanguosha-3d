local xieji = fk.CreateSkill({
  name = "mini_mou__xieji",
})

Fk:loadTranslationTable{
  ["mini_mou__xieji"] = "协击",
  [":mini_mou__xieji"] = "准备阶段，你可以选择一名其他角色，" ..
  "其回合的结束阶段，你可以选择至多两名本回合成为过【杀】的目标的角色，依次视为对这些角色使用一张无距离限制的【杀】，"..
  "然后你摸X张牌（X为本回合【杀】造成过的伤害总值，最大为3）。",

  ["#mini_mou__xieji-choose"] = "协击：选择一名其他角色，其结束阶段你可以视为使用【杀】",
  ["@mini_mou__xieji"] = "协击",
  ["#mini_mou__xieji-slash"] = "协击：你可以视为对至多两名角色使用【杀】",
  ["@@mini_mou__xieji"] = "协击",

  ["$mini_mou__xieji1"] = "敌军势大，你我，当合力共击之。",
  ["$mini_mou__xieji2"] = "此番出征东吴，弟，与兄同往！",
  ["$mini_mou__xieji3"] = "今不斩碧眼小儿之首，誓不回师！",
}

xieji:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  audio_index = { 1, 2 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xieji.name) and player.phase == Player.Start and
     #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mini_mou__xieji-choose",
      skill_name = xieji.name,
      cancelable = true
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMarkIfNeed(to, "@@mini_mou__xieji", player)
  end,
})

xieji:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  audio_index = 3,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xieji.name) and target.phase == Player.Finish and
      table.contains(target:getTableMark("@@mini_mou__xieji"), player) and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      if e.data.card.trueName == "slash" then
        return table.find(e.data.tos, function (p)
          return p ~= player and not p.dead and
            player:canUseTo(Fk:cloneCard("slash", nil, nil, xieji.name), p, { bypass_distances = true, bypass_times = true })
        end) ~= nil
      end
    end, Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local slash = Fk:cloneCard("slash", nil, nil, xieji.name)
    local targets = {} ---@type ServerPlayer[]
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      if e.data.card.trueName == "slash" then
        for _, p in ipairs(e.data.tos) do
          if p ~= player and not p.dead and
            player:canUseTo(slash, p, { bypass_distances = true, bypass_times = true }) then
            table.insertIfNeed(targets, p)
          end
        end
      end
    end, Player.HistoryTurn)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 2,
      prompt = "#mini_mou__xieji-slash",
      skill_name = xieji.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:useVirtualCard("slash", nil, player, event:getCostData(self).tos, xieji.name, true)
    if not player.dead then
      local n = 0
      room.logic:getActualDamageEvents(1, function (e)
        if e.data.card and e.data.card.trueName == "slash" then
          n = n + e.data.damage
          if n >= 3 then
            return true
          end
        end
      end, Player.HistoryTurn)
      if n > 0 then
        player:drawCards(math.min(3, n), xieji.name)
      end
    end
  end,
})

return xieji
