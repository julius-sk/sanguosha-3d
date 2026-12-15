local zongshi = fk.CreateSkill {
  name = "mini__zongshij",
}

Fk:loadTranslationTable{
  ["mini__zongshij"] = "纵适",
  [":mini__zongshij"] = "当你拼点后，若你赢，你可以随机获得一张锦囊牌；若你没赢，你可以获得你的拼点牌。",

  ["#mini__zongshij1-prey"] = "纵适：你可以随机获得一张锦囊牌",
  ["#mini__zongshij2-prey"] = "纵适：你可以收回你的拼点牌",

  ["$mini__zongshij1"] = "买卖不成，情义还在。",
  ["$mini__zongshij2"] = "此等小事，何须挂耳？",
}

zongshi:addEffect(fk.PindianResultConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zongshi.name) then
      if data.winner and data.winner == player then
        return true
      else
        local card = nil
        if data.from == player then
          card = data.fromCard
        elseif data.to == player then
          card = data.toCard
        end
        return card and player.room:getCardArea(card) == Card.Processing
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    if data.winner and data.winner == player then
      return player.room:askToSkillInvoke(player, {
        skill_name = zongshi.name,
        prompt = "#mini__zongshij1-prey",
      })
    else
      return player.room:askToSkillInvoke(player, {
        skill_name = zongshi.name,
        prompt = "#mini__zongshij2-prey",
      })
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.winner and data.winner == player then
      local cards = room:getCardsFromPileByRule(".|.|.|.|.|trick")
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, zongshi.name, nil, false, player)
      end
    else
      if data.from == player then
        room:moveCardTo(data.fromCard, Card.PlayerHand, player, fk.ReasonJustMove, zongshi.name, nil, false, player)
      elseif data.to == player then
        room:moveCardTo(data.toCard, Card.PlayerHand, player, fk.ReasonJustMove, zongshi.name, nil, false, player)
      end
    end
  end,
})

return zongshi
