
local skill = fk.CreateSkill {
  name = "baocheng__enemy_at_the_gates_skill",
}

Fk:loadTranslationTable{
  ["baocheng__enemy_at_the_gates_skill"] = "兵临城下",
}

skill:addEffect("cardskill", {
  prompt = "#mobile__enemy_at_the_gates_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected)
    return to_select ~= player
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local player = effect.from
    local to = effect.to
    local src = (effect.extra_data or {}).baocheng
    local cards = room:getNCards(4)
    local ids = table.simpleClone(cards)
    room:turnOverCardsFromDrawPile(player, cards, "mobile__enemy_at_the_gates_skill")
    while src and src:hasSkill("baocheng") and to and not to.dead do
      local hearts = table.filter(ids, function (id)
        return Fk:getCardById(id).suit == Card.Heart
      end)
      if #hearts > 0 and
        room:askToSkillInvoke(src, {
          skill_name = "baocheng",
          prompt = "#baocheng-prey::"..to.id..":"..(2 * #hearts),
        }) then
        for _, id in ipairs(hearts) do
          table.removeOne(cards, id)
        end
        room:moveCardTo(hearts, Card.PlayerHand, to, fk.ReasonJustMove, "baocheng", nil, true, to)
        ids = room:getNCards(2 * #hearts)
        room:turnOverCardsFromDrawPile(player, ids, "mobile__enemy_at_the_gates_skill")
        table.insertTableIfNeed(cards, ids)
      else
        break
      end
    end
    for _, id in ipairs(cards) do
      local card = Fk:getCardById(id)
      if card.trueName == "slash" and not player:prohibitUse(card) and not player:isProhibited(to, card) and to:isAlive() then
        room:useCard({
          card = card,
          from = player,
          tos = { to },
          extraUse = true,
          extra_data = { useByEnemyAtGate = true },
        })
      end
    end
    cards = table.filter(cards, function(id)
      return room:getCardArea(id) == Card.Processing
    end)
    if #cards > 0 then
      room:delay(#cards * 150)
      room:moveCardTo(table.reverse(cards), Card.DrawPile, nil, fk.ReasonPut, "mobile__enemy_at_the_gates_skill", nil, true, player)
    end
  end,
})

return skill
