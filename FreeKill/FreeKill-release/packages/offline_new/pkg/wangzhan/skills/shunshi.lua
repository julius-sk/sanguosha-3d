
local shunshi = fk.CreateSkill {
  name = "wzzz__shunshi",
}

Fk:loadTranslationTable{
  ["wzzz__shunshi"] = "顺势",
  [":wzzz__shunshi"] = "（团队模式中失去此技能）当你于回合外因〖连营〗而获得非基本牌时，你可以展示之并摸一张牌。",

  ["#wzzz__shunshi-invoke"] = "顺势：你可以展示获得的牌，摸一张牌",

  ["$wzzz__shunshi1"] = "势者，适也；适之则生，得之则强。",
  ["$wzzz__shunshi2"] = "审时度势，切不可轻动。",
}

shunshi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shunshi.name) and player.room:getCurrent() ~= player then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName == "ex__lianying" then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId).type ~= Card.TypeBasic and table.contains(player:getCardIds("h"), info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shunshi.name,
      prompt = "#wzzz__shunshi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and move.skillName == "ex__lianying" then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId) ~= Card.TypeBasic and table.contains(player:getCardIds("h"), info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    player:showCards(cards)
    if not player.dead then
      player:drawCards(1, shunshi.name)
    end
  end,
})

shunshi:addEffect(fk.GameStart, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(shunshi.name, true) and
      (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode"))
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "-wzzz__shunshi")
  end,
})

return shunshi
