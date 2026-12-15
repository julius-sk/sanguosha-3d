
local haoshi = fk.CreateSkill{
  name = "ofl_shi__haoshi",
}

Fk:loadTranslationTable{
  ["ofl_shi__haoshi"] = "好施",
  [":ofl_shi__haoshi"] = "结束阶段，你可以选择一名其他角色，你与其将手牌摸至体力上限，"..
  "然后直到你下次发动此技能，你与其可以如手牌般使用或打出对方的手牌，你或其因此失去最后的手牌时，你发动此技能。",

  ["#ofl_shi__haoshi-choose"] = "好施：选择一名角色，你与其将手牌摸至体力上限，双方可以如手牌般使用或打出对方的手牌",
  ["@[chara]ofl_shi__haoshi"] = "好施",

  ["$ofl_shi__haoshi1"] = "以其无私，故能成其私也。",
  ["$ofl_shi__haoshi2"] = "万贯家财，尽施百姓又何妨？",
  ["$ofl_shi__haoshi3"] = "今战事频起，百姓流离，吾安忍坐视？",
}

haoshi:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(haoshi.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = haoshi.name,
      prompt = "#ofl_shi__haoshi-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if player.maxHp > player:getHandcardNum() then
      player:drawCards(player.maxHp - player:getHandcardNum(), haoshi.name)
    end
    if to.maxHp > to:getHandcardNum() and not to.dead then
      to:drawCards(to.maxHp - to:getHandcardNum(), haoshi.name)
    end
    if player:hasSkill(haoshi.name, true) and not to.dead then
      room:setPlayerMark(player, "@[chara]ofl_shi__haoshi", to.id)
    end
  end,
})

haoshi:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    if player:getMark("@[chara]ofl_shi__haoshi") ~= 0 then
      for _, id in ipairs(Card:getIdList(data.card)) do
        if player.room:getCardArea(id) == Card.PlayerHand then
          local owner = player.room:getCardOwner(id)
          if owner then
            if owner == player and player:getMark("@[chara]ofl_shi__haoshi") == target.id then
              return true
            end
            if target == player and player:getMark("@[chara]ofl_shi__haoshi") == owner.id then
              return true
            end
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.ofl_shi__haoshi = data.extra_data.ofl_shi__haoshi or {}
    table.insertIfNeed(data.extra_data.ofl_shi__haoshi, player)
  end,
})

haoshi:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(haoshi.name) and
      (player:isKongcheng() or
      (player:getMark("@[chara]ofl_shi__haoshi") ~= 0 and
      player.room:getPlayerById(player:getMark("@[chara]ofl_shi__haoshi")):isKongcheng())) then
      for _, move in ipairs(data) do
        if move.from and (move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonResponse) then
          local parent_event = player.room.logic:getCurrentEvent().parent
          if parent_event ~= nil then
            if parent_event.event == GameEvent.UseCard or parent_event.event == GameEvent.RespondCard then
              local use = parent_event.data
              if use.extra_data and table.contains(use.extra_data.ofl_shi__haoshi or {}, player) then
                local cards = Card:getIdList(use.card)
                for _, info in ipairs(move.moveInfo) do
                  table.removeOne(cards, info.cardId)
                end
                return #cards == 0
              end
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@[chara]ofl_shi__haoshi", 0)
    if #room:getOtherPlayers(player, false) > 0 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = haoshi.name,
        prompt = "#ofl_shi__haoshi-choose",
        cancelable = true,
      })
      if #to > 0 then
        to = to[1]
        if player.maxHp > player:getHandcardNum() then
          player:drawCards(player.maxHp - player:getHandcardNum(), haoshi.name)
        end
        if to.maxHp > to:getHandcardNum() and not to.dead then
          to:drawCards(to.maxHp - to:getHandcardNum(), haoshi.name)
        end
        if player:hasSkill(haoshi.name, true) and not to.dead then
          room:setPlayerMark(player, "@[chara]ofl_shi__haoshi", to.id)
        end
      end
    end
  end,
})

haoshi:addEffect("filter", {
  handly_cards = function(self, player)
    local cards = {}
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      if player:getMark("@[chara]ofl_shi__haoshi") == p.id or
        p:getMark("@[chara]ofl_shi__haoshi") == player.id then
        table.insertTable(cards, p:getCardIds("h"))
      end
    end
    if #cards > 0 then
      return cards
    end
  end,
})

haoshi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@[chara]ofl_shi__haoshi", 0)
end)

return haoshi
