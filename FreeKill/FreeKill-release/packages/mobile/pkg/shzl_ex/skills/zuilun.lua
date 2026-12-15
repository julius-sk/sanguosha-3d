
local zuilun = fk.CreateSkill {
  name = "m_ex__zuilun",
}

Fk:loadTranslationTable{
  ["m_ex__zuilun"] = "罪论",
  [":m_ex__zuilun"] = "准备阶段，你可以摸0~3张牌。"..
  "本回合的结束阶段，你观看牌堆顶三张牌，根据你达成的以下条件数：1.手牌数为全场最少；2.本回合造成过伤害；3.本回合未弃置过牌。"..
  "若达成条件数大于等于你本回合因“罪论”摸牌数，你可以获得至多达成条件数的牌，并将剩余牌以任意顺序放回牌堆顶。"..
  "若达成条件数小于等于你本回合因“罪论”摸牌数，你须与一名其他角色失去1点体力。"..
  "乘势：你可以使用一张牌（无距离限制且不可被响应）。",

  ["#m_ex__zuilun-invoke"] = "罪论：你可以摸0~3张牌",
  ["@m_ex__zuilun-turn"] = "罪论",
  ["#m_ex__zuilun-use"] = "罪论：你可以使用一张牌（无距离限制且不可被响应）",
  ["#m_ex__zuilun-arrange"] = "罪论：请选择至多 %arg 张牌获得，其余放回牌堆顶",

  ["$m_ex__zuilun1"] = "",
  ["$m_ex__zuilun2"] = "",
}

zuilun:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zuilun.name) and player.phase == Player.Start
  end,
  on_cost = function (self,event, target, player, data)
    local room = player.room
    local n = room:askToNumber(player, {
      skill_name = zuilun.name,
      prompt = "#m_ex__zuilun-invoke",
      min = 0,
      max = 3,
      cancelable = true,
    })
    if n then
      event:setCostData(self, { choice = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    room:setPlayerMark(player, "@m_ex__zuilun-turn", tostring(n))
    if n > 0 then
      player:drawCards(n, zuilun.name)
    end
  end,
})

zuilun:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zuilun.name) and player.phase == Player.Finish and
      player:getMark("@m_ex__zuilun-turn") ~= 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    if table.every(room:getAlivePlayers(false), function(p)
      return p:getHandcardNum() >= player:getHandcardNum()
    end) then
      n = n + 1
    end
    if #room.logic:getActualDamageEvents(1, function (e)
      return e.data.from == player
    end, Player.HistoryTurn) > 0 then
      n = n + 1
    end
    if #room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard and
          table.find(move.moveInfo, function (info)
            return info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip
          end) then
          return true
        end
      end
    end, Player.HistoryTurn) == 0 then
      n = n + 1
    end
    local n2 = math.floor(tonumber(player:getMark("@m_ex__zuilun-turn")))
    if n >= n2 then
      local cards = room:getNCards(3)
      local result = room:askToGuanxing(player, {
        cards = cards,
        area_names = { "Top", "toObtain" },
        top_limit = { 3 - n, 3 },
        bottom_limit = { 1, n },
        skill_name = zuilun.name,
        skip = true,
        prompt = "#m_ex__zuilun-arrange:::" .. n,
      })
      if #result.top > 0 then
        for i = #result.top, 1, -1 do
          table.removeOne(room.draw_pile, result.top[i])
          table.insert(room.draw_pile, 1, result.top[i])
        end
        room:syncDrawPile()
      end
      if #result.bottom > 0 then
        room:moveCardTo(result.bottom, Player.Hand, player, fk.ReasonJustMove, zuilun.name, nil, false, player)
        if player.dead then return end
      end
    end
    if n <= n2 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = zuilun.name,
        prompt = "#zuilun-choose",
        cancelable = false,
      })[1]
      room:loseHp(player, 1, zuilun.name)
      if not to.dead then
        room:loseHp(to, 1, zuilun.name)
      end
      if player.dead then return end
    end
    if n == n2 then
      local use = room:askToPlayCard(player, {
        skill_name = zuilun.name,
        prompt = "#m_ex__zuilun-use",
        cancelable = true,
        extra_data = {
          bypass_distances = true,
          bypass_times = true,
          extraUse = true,
        },
        skip = true,
      })
      if use then
        use.disresponsiveList = table.simpleClone(room.players)
        room:useCard(use)
      end
    end
  end,
})

return zuilun
