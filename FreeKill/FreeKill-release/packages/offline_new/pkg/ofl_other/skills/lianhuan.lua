local lianhuan = fk.CreateSkill {
  name = "ofl_ex__lianhuan",
}

Fk:loadTranslationTable {
  ["ofl_ex__lianhuan"] = "连环",
  [":ofl_ex__lianhuan"] = "出牌阶段限X次，你可以将一张牌当【铁索连环】使用，结算后目标角色随机均分手牌（无法均分的手牌交给你，X为洗牌的次数+1）。",

  ["#ofl_ex__lianhuan"] = "连环：你可以将一张牌当【铁索连环】使用，结算后目标角色随机均分手牌",
}

lianhuan:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#ofl_ex__lianhuan",
  handly_pile = true,
  include_equip=true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("iron_chain")
    c.skillName = lianhuan.name
    c:addSubcard(cards[1])
    return c
  end,
  after_use = function(self, player, use)
    if #table.filter(use.tos, function(p)
          return not p.dead
        end) > 1 then
      local room = player.room
      local cards, moves = {}, {}
      for _, p in ipairs(use.tos) do
        if not p:isKongcheng() then
          table.insertTable(cards, p:getCardIds("h"))
          table.insert(moves, {
            ids = p:getCardIds("h"),
            from = p,
            toArea = Card.Processing,
            moveReason = fk.ReasonJustMove,
            skillName = lianhuan.name,
            moveVisible = false,
          })
        end
      end
      if #moves == 0 then return end
      room:shuffleTable(cards)
      room:moveCards(table.unpack(moves))
      local targets = table.filter(use.tos, function(p)
        return not p.dead
      end)
      if #targets > 0 then
        moves = {}
        local index = 1
        for i = 1, #targets do
          local ids = {}
          for _ = 1, #cards // #targets do
            if index <= #cards then
              table.insert(ids, cards[index])
              index = index + 1
            end
          end
          table.insert(moves, {
            ids = ids,
            from = nil,
            to = targets[i],
            toArea = Card.PlayerHand,
            moveReason = fk.ReasonJustMove,
            skillName = lianhuan.name,
            moveVisible = false,
          })
        end
        room:moveCards(table.unpack(moves))
      end
      cards = table.filter(cards, function(id)
        return room:getCardArea(id) == Card.Processing
      end)
      if #cards > 0 then
        if not player.dead then
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, lianhuan.name, nil, false, player)
        else
          room:cleanProcessingArea(cards)
        end
      end
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(lianhuan.name, Player.HistoryPhase) < 1 + player:getMark(lianhuan.name)
  end,
})

lianhuan:addEffect(fk.AfterDrawPileShuffle, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(lianhuan.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, lianhuan.name, 1)
  end,
})

return lianhuan
