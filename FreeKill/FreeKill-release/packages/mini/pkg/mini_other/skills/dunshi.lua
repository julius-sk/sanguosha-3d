local dunshi = fk.CreateSkill {
  name = "mini__dunshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__dunshi"] = "吨势",
  [":mini__dunshi"] = "锁定技，准备阶段，你展示三张手牌，其他角色依次可以弃置任意张牌并选择等量张展示牌（共计至多三张）。"..
  "然后你将未选择的展示牌与牌堆或弃牌堆中的【无中生有】交换，其他角色本回合不能使用与交换牌牌名相同的牌。",

  ["#mini__dunshi-invoke"] = "吨势：请展示三张手牌，与牌堆或弃牌堆中的【无中生有】交换",
  ["#mini__dunshi-discard"] = "吨势：你可以弃置至多%arg张牌，选择 %src 等量展示牌不与【无中生有】交换",

  ["$mini__dunshi1"] = "力拔山兮气盖世！",
  ["$mini__dunshi2"] = "以我这体格，你会被压扁的！",
}

dunshi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dunshi.name) and player.phase == Player.Start and
      not player:isKongcheng()
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 3,
      max_num = 3,
      include_equip = false,
      skill_name = dunshi.name,
      prompt = "#mini__dunshi-invoke",
      cancelable = false,
    })
    player:showCards(cards)
    if player.dead then return end
    local n = 3
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p:isNude() then
        local ids = room:askToDiscard(p, {
          min_num = 1,
          max_num = n,
          include_equip = true,
          skill_name = dunshi.name,
          cancelable = true,
          prompt = "#mini__dunshi-discard:"..player.id.."::"..n,
        })
        if #ids > 0 then
          n = n - #ids
          if not p.dead then
            ids = room:askToChooseCards(p, {
              target = player,
              min = #ids,
              max = #ids,
              flag = { card_data = { { player.general, cards }  } },
              skill_name = dunshi.name,
            })
            for _, id in ipairs(ids) do
              table.removeOne(cards, id)
            end
            if #cards == 0 or n == 0 or player.dead then return end
          end
        end
      end
    end
    cards = table.filter(cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #cards == 0 then return end
    local ids = room:getCardsFromPileByRule("ex_nihilo", #cards, "allPiles")
    if #ids == 0 then return end
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      for _, id in ipairs(cards) do
        room:addTableMarkIfNeed(p, "mini__dunshi-turn", Fk:getCardById(id).trueName)
      end
    end
    local moves = {}
    for i = 1, math.min(#cards, #ids) do
      table.insert(moves, {
        ids = {cards[i]},
        from = player,
        toArea = room:getCardArea(ids[i]),
        moveReason = fk.ReasonJustMove,
        proposer = player,
        skillName = dunshi.name,
        drawPilePosition = table.indexOf(room.draw_pile, ids[i]),
      })
      table.insert(moves, {
        ids = {ids[i]},
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        proposer = player,
        skillName = dunshi.name,
      })
    end
    room:moveCards(table.unpack(moves))
  end,
})

dunshi:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return card and table.contains(player:getTableMark("mini__dunshi-turn"), card.trueName)
  end,
})

return dunshi
