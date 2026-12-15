local jinglve = fk.CreateSkill {
  name = "mini__jinglve",
}

Fk:loadTranslationTable{
  ["mini__jinglve"] = "景略",
  [":mini__jinglve"] = "出牌阶段限一次，若场上没有“死士”牌，你可以观看一名其他角色的手牌，将其中一张牌标记为“死士”。" ..
  "当“死士”牌被其使用时，你令此牌无效；当“死士”不因使用进入弃牌堆后，或其回合结束时“死士”在其区域内，你获得之。",

  ["#mini__jinglve"] = "景略：观看一名其他角色的手牌，将其中一张牌标记为“死士”",

  ["$mini__jinglve1"] = "安待良机，自有舍身报吾之士。",
  ["$mini__jinglve2"] = "察局备间，保诸事不虞。",
}

jinglve:addEffect("active", {
  anim_type = "control",
  prompt = "#mini__jinglve",
  can_use = function(self, player)
    return player:usedSkillTimes(jinglve.name, Player.HistoryPhase) < 1 and
      table.every(Fk:currentRoom().alive_players, function(p)
        return table.every(p:getCardIds("ej"), function(id)
          return Fk:getCardById(id):getMark("_mini__sishi") == 0
        end)
      end)
  end,
  card_num = 0,
  card_filter = Util.FalseFunc,
  target_num = 1,
  target_filter = function(self, player, to_select, selected)
    return #selected < 1 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cid = room:askToChooseCard(player, {
      target = target,
      flag = { card_data = { { "$Hand", target:getCardIds("h") } } },
      skill_name = jinglve.name
    })
    room:setCardMark(Fk:getCardById(cid), "_mini__sishi", { target.id, player.id })
    local mark_name = "_mini__jinglve_now-" .. tostring(player.id)
    room:addTableMarkIfNeed(target, mark_name, cid)
    room:addTableMarkIfNeed(player, "_mini__jinglve", target.id)
  end,
})

jinglve:addEffect(fk.CardUsing, {
  is_delay_effect = true,
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    local mark
    for _, id in ipairs(Card:getIdList(data.card)) do
      if Fk:getCardById(id):getMark("_mini__sishi") ~= 0 then
        if not mark then
          mark = Fk:getCardById(id):getMark("_mini__sishi")
        elseif mark ~= Fk:getCardById(id):getMark("_mini__sishi") then
          return false
        end
      else
        return false
      end
    end
    return mark and mark[1] == target.id and mark[2] == player.id
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = {target} } )
    return true
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified()
  end,
})

jinglve:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not player.dead then
      for _, move in ipairs(data) do
        if move.moveReason ~= fk.ReasonUse and move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId):getMark("_mini__sishi") ~= 0 and
              Fk:getCardById(info.cardId):getMark("_mini__sishi")[2] == player.id then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.moveReason ~= fk.ReasonUse and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId):getMark("_mini__sishi") ~= 0 and
            Fk:getCardById(info.cardId):getMark("_mini__sishi")[2] == player.id then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    for _, p in ipairs(room.alive_players) do
      local mark = p:getMark("_mini__jinglve_now-" .. player.id)
      if mark ~= 0 then
        for i = #mark, 1, -1 do
          if table.contains(cards, mark[i]) then
            table.remove(mark, i)
          end
        end
        room:setPlayerMark(p, "_mini__jinglve_now-" .. player.id, #mark > 0 and mark or 0)
      end
    end
    room:obtainCard(player, cards, true, fk.ReasonPrey, player, jinglve.name)
  end,
})

jinglve:addEffect(fk.TurnEnd, {
  is_delay_effect = true,
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target:getMark("_mini__jinglve_now-" .. player.id) ~= 0 and player:isAlive() then
      for _, id in ipairs(target:getMark("_mini__jinglve_now-" .. player.id)) do
        if table.find(target:getCardIds("hej"), function (id2)
          return id2 == id
        end) then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    local mark = target:getMark("_mini__jinglve_now-" .. player.id)
    for i = #mark, 1, -1 do
      local id = mark[i]
      if table.find(target:getCardIds("hej"), function (id2)
        return id2 == id
      end) then
        table.remove(mark, i)
        room:setCardMark(Fk:getCardById(id), "_mini__sishi", 0)
        table.insert(cards, id)
      end
    end
    room:setPlayerMark(target, "_mini__jinglve_now-" .. player.id, mark)
    room:obtainCard(player, cards, true, fk.ReasonPrey, player, jinglve.name)
  end,
})

return jinglve
