
local luoshen = fk.CreateSkill({
  name = "mini_mou__luoshen",
})

Fk:loadTranslationTable{
  ["mini_mou__luoshen"] = "洛神",
  [":mini_mou__luoshen"] = "准备阶段，你可以选择一名有手牌的其他角色，自其开始X名其他角色依次展示一张手牌（X为场上存活角色数的一半，向上取整）："..
  "若为黑色，你获得之（本回合不计入手牌上限）；若为红色，你可以使用之（无次数限制且不计入次数）；否则你弃置展示牌。",

  ["#mini_mou__luoshen-choose"] = "洛神：选择一名有手牌的其他角色作为起始角色",
  ["#mini_mou__luoshen-show"] = "洛神：请展示一张手牌，若为黑色则 %src 获得，若为红色则 %src 可以使用",
  ["#mini_mou__luoshen-use"] = "洛神：你可以使用此牌",
  ["@@mini_mou__luoshen-inhand-turn"] = "洛神",

  ["$mini_mou__luoshen1"] = "",
  ["$mini_mou__luoshen2"] = "",
}

luoshen:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luoshen.name) and player.phase == Player.Start and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isKongcheng()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#mini_mou__luoshen-choose",
      skill_name = luoshen.name
    })
    if #to > 0 then
      event:setCostData(self, { tos = to } )
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local x = (#room.alive_players + 1) // 2
    local to = event:getCostData(self).tos[1]
    local targets = { to }
    for _ = 2, x do
      to = to:getNextAlive(true)
      if to == player then
        to = to:getNextAlive(true)
      end
      table.insertIfNeed(targets, to)
    end
    room:doIndicate(player, targets)
    for _, p in ipairs(targets) do
      if player.dead then break end
      if p:isAlive() and not p:isKongcheng() then
        local cards = room:askToCards(p, {
          min_num = 1,
          max_num = 1,
          skill_name = luoshen.name,
          cancelable = false,
          prompt = "#mini_mou__luoshen-show:" .. player.id,
        })
        p:showCards(cards)
        if table.contains(p:getCardIds("h"), cards[1]) then
          local card = Fk:getCardById(cards[1])
          if card.color == Card.Red then
            local use = room:askToUseRealCard(player, {
              pattern = cards,
              skill_name = luoshen.name,
              prompt = "#mini_mou__luoshen-use",
              expand_pile = cards,
              cancelable = true,
            })
            if not use then
              room:throwCard(cards, luoshen.name, p, player)
            end
          elseif card.color == Card.Black then
            room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, luoshen.name, nil, true, player, "@@mini_mou__luoshen-inhand-turn")
          else
            room:throwCard(cards, luoshen.name, p, player)
          end
        end
      end
    end
  end,
})

luoshen:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@mini_mou__luoshen-inhand-turn") > 0
  end,
})

return luoshen
