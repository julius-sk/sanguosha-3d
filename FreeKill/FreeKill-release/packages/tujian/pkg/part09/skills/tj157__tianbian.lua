-- General: 谋秦宓 (tj157__mouqinmi) / Skill: 天辩
-- adapted from yj/pkg/yj2017/skills/tianbian.lua
local tianbian = fk.CreateSkill {
  name = "tj157__tianbian",
}

Fk:loadTranslationTable{
  ["tj157__tianbian"] = "天辩",
  [":tj157__tianbian"] = "当你拼点时，你可以改为用牌堆顶的一张牌进行拼点。当你拼点的牌亮出后，若此牌花色为♥，则点数视为K。若你拼点赢，你可以摸一张牌。当你因非使用而失去最后一张手牌时，你可以摸一张牌。你拼点每连赢三次，你获得一点护甲。",

  ["#tj157__tianbian-draw"] = "天辩：是否摸一张牌？",
  ["@tj157__tianbian_win"] = "天辩连胜",
  ["#tj157__tianbian-invoke"] = "天辩：是否用牌堆顶牌拼点？",

}

tianbian:addEffect(fk.StartPindian, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tianbian.name) then
      if player == data.from then
        return not data.fromCard
      else
        return table.contains(data.tos, player) and not (data.results[player] and data.results[player].toCard)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tianbian.name,
      prompt = "#tj157__tianbian-invoke"
    })
  end,
  on_use = function(self, event, target, player, data)
    if player == data.from then
      data.fromCard = Fk:getCardById(player.room:getNCards(1)[1])
    else
      data.results[player] = data.results[player] or {}
      data.results[player].toCard = Fk:getCardById(player.room:getNCards(1)[1])
    end
  end,
})

tianbian:addEffect(fk.PindianCardsDisplayed, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(tianbian.name) then
      if player == data.from and data.fromCard.suit == Card.Heart then
        return true
      elseif data.results[player] and data.results[player].toCard.suit == Card.Heart then
        return true
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:changePindianNumber(data, player, 13, tianbian.name)
  end,
})

-- win bookkeeping: every three consecutive pindian wins grant 1 shield
tianbian:addEffect(fk.PindianResultConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tianbian.name) and data.winner == player
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tianbian.name,
      prompt = "#tj157__tianbian-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tianbian.name)
  end,
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tianbian.name, true) and (data.from == player or data.to == player)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if data.winner == player then
      room:addPlayerMark(player, "@tj157__tianbian_win", 1)
      if player:getMark("@tj157__tianbian_win") >= 3 then
        room:setPlayerMark(player, "@tj157__tianbian_win", 0)
        room:changeShield(player, 1)
      end
    else
      room:setPlayerMark(player, "@tj157__tianbian_win", 0)
    end
  end,
})

-- losing the last hand card other than by using it
tianbian:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tianbian.name) and player:isKongcheng() then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason ~= fk.ReasonUse then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tianbian.name,
      prompt = "#tj157__tianbian-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tianbian.name)
  end,
})

-- AI: draws are free. For the pindian card, use the deck top unless I hold a ♥ (counts as K) or a J+ card.
tianbian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if (ai.data[2] or "") ~= "#tj157__tianbian-invoke" then return true end
    return not table.find(ai.player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.suit == Card.Heart or c.number >= 11
    end)
  end,
})

return tianbian
