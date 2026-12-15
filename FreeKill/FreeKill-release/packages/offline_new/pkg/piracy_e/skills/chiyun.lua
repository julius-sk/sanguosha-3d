
local chiyun = fk.CreateSkill {
  name = "ofl_shi__chiyun",
}

Fk:loadTranslationTable{
  ["ofl_shi__chiyun"] = "炽沄",
  [":ofl_shi__chiyun"] = "你每阶段首次获得牌后，你可以交给一名其他角色任意张牌，其选择一项："..
  "1.展示所有手牌，你对其造成1点火焰伤害；2.你摸交给其两倍数量的牌，横置其。",

  ["#ofl_shi__chiyun-invoke"] = "炽沄：你可以交给一名其他角色任意张牌",
  ["ofl_shi__chiyun_display"] = "展示手牌并受到%src的火焰伤害",
  ["ofl_shi__chiyun_draw"] = "%src摸%arg张牌且你横置",

  ["$ofl_shi__chiyun1"] = "孙郎既有凌霄壮魄，瑜当馈以展志青天。",
  ["$ofl_shi__chiyun2"] = "但凭瑜之能器，成江东璧才之愿。",
}

chiyun:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(chiyun.name) and not player:isNude() then
      local room = player.room
      local eventId = player:getMark("ofl_shi__chiyun-phase")
      if eventId == 0 then
        room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
          if table.find(e.data, function(move)
            return move.to == player and move.toArea == Card.PlayerHand
          end) then
            eventId = e.id
            room:setPlayerMark(player, "ofl_shi__chiyun-phase", eventId)
            return true
          end
        end, Player.HistoryPhase)
      end
      return eventId == room.logic:getCurrentEvent().id
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = #player:getCardIds("he"),
      targets = room:getOtherPlayers(player, false),
      pattern = ".",
      skill_name = chiyun.name,
      prompt = "#ofl_shi__chiyun-invoke",
    })
    if #tos == 1 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = event:getCostData(self).cards or {}
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, chiyun.name, nil, false, player)
    if to.dead then return end
    local choices = { "ofl_shi__chiyun_display:" .. player.id, "ofl_shi__chiyun_draw:" .. player.id .. "::" .. (2 * #cards) }
    if player:getMark("@@ofl_shi__xiongzi") == 0 then
      local choice = room:askToChoice(to, {
        choices = choices,
        skill_name = chiyun.name,
      })
      table.remove(choices, choice:startsWith("ofl_shi__chiyun_display") and 2 or 1)
    end
    for _, choice in ipairs(choices) do
      if choice:startsWith("ofl_shi__chiyun_display") then
        to:showCards(to:getCardIds("h"))
        if not to.dead then
          room:damage{
            from = player,
            to = to,
            damage = 1,
            damageType = fk.FireDamage,
            skillName = chiyun.name,
          }
        end
      else
        if not player.dead then
          player:drawCards(2 * #cards, chiyun.name)
        end
        if not to.dead and not to.chained then
          to:setChainState(true)
        end
      end
    end
  end,
})

return chiyun
