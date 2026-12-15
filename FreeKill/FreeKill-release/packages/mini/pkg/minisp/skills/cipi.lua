
local cipi = fk.CreateSkill {
  name = "cipi",
}

Fk:loadTranslationTable{
  ["cipi"] = "辞辟",
  [":cipi"] = "每回合限一次，当你于摸牌阶段外获得牌时/你使用【酒】时，你可以将获得的牌置入弃牌堆/令此【酒】无效，然后令一名其他角色摸两张牌。",

  ["#cipi-ask"] = "辞辟：你可以将获得的牌置入弃牌堆，然后令一名其他角色摸两张牌",
  ["#cipi-invoke"] = "辞辟：你可以令此【酒】无效，然后令一名其他角色摸两张牌",
  ["#cipi-choose"] = "辞辟：令一名其他角色摸两张牌",

  ["$cipi1"] = "",
  ["$cipi2"] = "",
}

cipi:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(cipi.name) and player.phase ~= Player.Draw and
      player:usedSkillTimes(cipi.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = cipi.name,
      prompt = "#cipi-ask",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonJustMove, cipi.name, nil, true, player)
    if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = cipi.name,
      prompt = "#cipi-choose",
      cancelable = false,
    })[1]
    to:drawCards(2, cipi.name)
  end,
})

cipi:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(cipi.name) and
      data.card.trueName == "analeptic" and
      player:usedSkillTimes(cipi.name, Player.HistoryTurn) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = cipi.name,
      prompt = "#cipi-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    data:setNullified()
    if #room:getOtherPlayers(player, false) == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = cipi.name,
      prompt = "#cipi-choose",
      cancelable = false,
    })[1]
    to:drawCards(2, cipi.name)
  end,
})

return cipi
