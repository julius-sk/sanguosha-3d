
local qingjian = fk.CreateSkill{
  name = "nos__qingjian",
}

Fk:loadTranslationTable{
  ["nos__qingjian"] = "清俭",
  [":nos__qingjian"] = "当你于摸牌阶段外获得牌后，你可以将其中任意数量的牌交给一名其他角色。",

  ["#nos__qingjian-invoke"] = "清俭：你可以将其中任意张牌交给一名其他角色",

  ["$nos__qingjian1"] = "福生于清俭，德生于卑退。",
  ["$nos__qingjian2"] = "钱财，乃身外之物。",
}

qingjian:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(qingjian.name) and
      player.phase ~= Player.Draw and not player:isKongcheng() and
      #player.room:getOtherPlayers(player, false) > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Player.Hand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = #ids,
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      skill_name = qingjian.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#nos__qingjian-invoke",
      cancelable = true,
    })
    if #to > 0 and #cards > 0 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, to, fk.ReasonGive, qingjian.name, nil, false, player)
  end,
})

return qingjian
