local jieshu = fk.CreateSkill {
  name = "ofl__jieshu",
}

Fk:loadTranslationTable{
  ["ofl__jieshu"] = "解术",
  [":ofl__jieshu"] = "当你使用指定目标的牌结算结束后，你可以获得之且此牌本轮不能指定相同目标，" ..
  "然后你回合使用此牌无距离限制且不能通过〖解术〗获得。",

  ["#ofl__jieshu-invoke"] = "解术：你可以获得%arg，本轮此牌不能指定相同目标",
  ["@@ofl__jieshu-round"] = "解术",
}

jieshu:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(jieshu.name) and
      #data.tos > 0 and
      table.contains(
        { Card.Processing, Card.PlayerEquip, Card.PlayerJudge },
        player.room:getCardArea(data.card)
      ) and
      not table.contains(player:getTableMark("ofl__jieshu-turn"), data.card:getEffectiveId())
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jieshu.name,
      prompt = "#ofl__jieshu-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #Card:getIdList(data.card) == 1 then
      local id = Card:getIdList(data.card)[1]
      local mark = Fk:getCardById(id, true):getTableMark("@@ofl__jieshu-round")
      table.insertTableIfNeed(mark, data.tos)
      room:setCardMark(Fk:getCardById(id, true), "@@ofl__jieshu-round", mark)
      room:addTableMarkIfNeed(player, "ofl__jieshu-turn", id)
    end
    room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, jieshu.name, nil, true, player)
  end,
})

jieshu:addEffect("prohibit", {
  is_prohibited = function (self, from, to, card)
    return card and table.contains(card:getTableMark("@@ofl__jieshu-round"), to)
  end,
})

jieshu:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and table.contains(player:getTableMark("ofl__jieshu-turn"), card.id)
  end,
})

return jieshu
