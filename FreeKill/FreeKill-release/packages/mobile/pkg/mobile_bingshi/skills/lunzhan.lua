
local lunzhan = fk.CreateSkill{
  name = "m_shi__lunzhan",
}

Fk:loadTranslationTable{
  ["m_shi__lunzhan"] = "轮战",
  [":m_shi__lunzhan"] = "出牌阶段内，你不因本技能使用牌结算完成后，若此牌与你使用的上一张牌有相同目标，"..
  "你可以弃置手牌中一个牌名的基本牌，增加等同于弃牌数的手牌上限，视为使用一张指定这些相同目标角色的【决斗】。"..
  "此【决斗】结算中，你失去最后一张手牌后，将手牌摸至手牌上限；结算后，若你未失去过最后的手牌，你回复1点体力并重置手牌上限。",

  ["#m_shi__lunzhan-invoke"] = "轮战：你可以弃置一种基本牌，增加等量手牌上限，视为使用指定相同目标角色的【决斗】",

  ["$m_shi__lunzhan1"] = "",
  ["$m_shi__lunzhan2"] = "",
}

lunzhan:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(lunzhan.name) and player.phase == Player.Play and
      not table.contains(data.card.skillNames, lunzhan.name) and not player:isKongcheng() then
      local yes = false
      player.room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
        if e.data ~= data and e.data.from == player then
          for _, p in ipairs(data.tos) do
            if table.contains(e.data.tos, p) and not p.dead and
              p ~= player and not player:isProhibited(p, Fk:cloneCard("duel", nil, nil, lunzhan.name)) then
              yes = true
            end
          end
          return true
        end
      end, nil, Player.HistoryGame)
      return yes
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    for _, id in ipairs(player:getCardIds("h")) do
      if Fk:getCardById(id, true).type == Card.TypeBasic and not player:prohibitDiscard(id) then
        table.insertIfNeed(choices, Fk:getCardById(id, true).trueName)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = lunzhan.name,
      prompt = "#m_shi__lunzhan-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id, true).trueName == choice
    end)
    local tos = {}
    room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
      if e.data ~= data and e.data.from == player then
        for _, p in ipairs(data.tos) do
          if table.contains(e.data.tos, p) and
            p ~= player and not player:isProhibited(p, Fk:cloneCard("duel", nil, nil, lunzhan.name)) then
            table.insertIfNeed(tos, p)
          end
        end
        return true
      end
    end, nil, Player.HistoryGame)
    room:throwCard(cards, lunzhan.name, player, player)
    tos = table.filter(tos, function (p)
      return not p.dead
    end)
    if #tos == 0 then return end
    room:addPlayerMark(player, lunzhan.name, #tos)
    room:setPlayerMark(player, "m_shi__lunzhan-phase", 1)
    room:sortByAction(tos)
    room:useVirtualCard("duel", nil, player, tos, lunzhan.name)
    room:setPlayerMark(player, "m_shi__lunzhan-phase", 0)
    if player:getMark("m_shi__lunzhan_nokongcheng-phase") > 0 then
      room:setPlayerMark(player, "m_shi__lunzhan_nokongcheng-phase", 0)
    elseif not player.dead then
      room:setPlayerMark(player, lunzhan.name, 0)
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = lunzhan.name,
      }
    end
  end,
})

lunzhan:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:getMark("m_shi__lunzhan-phase") > 0 and player:isKongcheng() then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "m_shi__lunzhan_nokongcheng-phase", 1)
    player:drawCards(player:getMaxCards() - player:getHandcardNum(), lunzhan.name)
  end,
})

lunzhan:addEffect("maxcards", {
  correct_func = function (self, player)
    return player:getMark(lunzhan.name)
  end,
})

return lunzhan
