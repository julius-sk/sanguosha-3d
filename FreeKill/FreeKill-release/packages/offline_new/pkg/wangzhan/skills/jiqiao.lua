
local jiqiao = fk.CreateSkill{
  name = "wzzz__jiqiao",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__jiqiao"] = "机巧",
  [":wzzz__jiqiao"] = "限定技，出牌阶段开始时，你可以弃置任意张装备牌，然后亮出牌堆顶两倍数量的牌，获得其中所有非装备牌。",

  ["#wzzz__jiqiao-invoke"] = "机巧：你可以弃置任意张装备牌，亮出牌堆顶两倍的牌，获得其中所有非装备牌",

  ["$wzzz__jiqiao1"] = "我有一计，军师不妨猜猜看。",
  ["$wzzz__jiqiao2"] = "此计，比卧龙如何？",
}

jiqiao:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiqiao.name) and player.phase == Player.Play and
      not player:isNude() and player:usedSkillTimes(jiqiao.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = jiqiao.name,
      pattern = ".|.|.|.|.|equip",
      prompt = "#wzzz__jiqiao-invoke",
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, jiqiao.name, player, player)
    if player.dead then return end
    local cards = room:getNCards(2 * #event:getCostData(self).cards)
    room:turnOverCardsFromDrawPile(player, cards, jiqiao.name)
    room:delay(1000)
    local ids = table.filter(cards, function (id)
      return Fk:getCardById(id).type ~= Card.TypeEquip
    end)
    if #ids > 0 then
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, jiqiao.name, nil, true, player)
    end
    room:cleanProcessingArea(cards)
  end,
})

return jiqiao
