local shenduanl = fk.CreateSkill {
  name = "shenduanl",
}

Fk:loadTranslationTable{
  ["shenduanl"] = "审断",
  [":shenduanl"] = "当你拼点时，你可以弃置一张牌，改为用牌堆中点数最大的一张牌拼点。"..
  "当一次拼点结算后，赢的角色的拼点牌置于牌堆底，然后本次用K拼点的角色各摸一张牌堆中点数最小的牌。",

  ["#shenduanl-invoke"] = "审断：你可以弃置一张牌，改为用牌堆中点数最大的一张牌拼点",

  ["$shenduanl1"] = "三军在御，彳亍于千钧之际，非良将之所为。",
  ["$shenduanl2"] = "水无常形，兵无常势，适其机则立断。",
}

shenduanl:addEffect(fk.StartPindian, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shenduanl.name) and not player:isNude() then
      if player == data.from then
        return not data.fromCard
      else
        return table.contains(data.tos, player) and not (data.results[player] and data.results[player].toCard)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = shenduanl.name,
      prompt = "#shenduanl-invoke",
      cancelable = true,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, shenduanl.name, player, player)
    --将牌堆中点数最大的随机一张牌作为拼点牌
    local n = 0
    local ids = {}
    for _, id in ipairs(room.draw_pile) do
      local n1 = Fk:getCardById(id).number
      if n < n1 then
        n = n1
        ids = { id }
      elseif n == n1 then
        table.insert(ids, id)
      end
    end
    if #ids == 0 then return end
    local id = room:tableRandomPick(ids)
    if player == data.from then
      data.fromCard = Fk:getCardById(id)
    else
      data.results[player] = data.results[player] or {}
      data.results[player].toCard = Fk:getCardById(id)
    end
  end,
})

--待定：多人拼点如何结算未知，会有很复杂的情况，如Q拼J和K，Q是否放，依次放还是同时放以及顺序
--暂定：当拼点事件结算结束后（比纵适晚），你选择所有拼点牌点数为K的角色▶
--从你开始按逆时针方向这些角色依次执行：若其存活，
--1.若其赢（赢过一次就行？），其将其拼点的牌置于牌堆底；
--2.获得从牌堆底开始第一张点数最小的牌。
shenduanl:addEffect(fk.PindianFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shenduanl.name) then
      --必须有K参与的拼点才能发动
      if data.fromCard and data.fromCard.number == 13 then
        return true
      end
      for _, result in pairs(data.results) do
        if result.toCard and result.toCard.number == 13 then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    --可以对死亡角色发动！
    local tos = {}
    if data.fromCard and data.fromCard.number == 13 then
      tos = { data.from }
    end
    for p, result in pairs(data.results) do
      if result.toCard and result.toCard.number == 13 then
        table.insertIfNeed(tos, p)
      end
    end
    --从发动者开始逆时针结算
    player.room:sortByAction(tos, player)
    event:setCostData(self, { tos = tos })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos ---@type ServerPlayer[]

    for _, p in ipairs(tos) do
      if not p.dead then
        local movePindianCard = function(card, proposer)
          local id = card:getEffectiveId()
          if room:getCardArea(id) == Card.Processing then
            room:moveCards {
              ids = { id },
              toArea = Card.DrawPile,
              moveReason = fk.ReasonJustMove,
              skillName = shenduanl.name,
              proposer = proposer,
              moveVisible = true,
              drawPilePosition = -1
            }
          end
        end
        if data.from == p then
          for _, result in pairs(data.results) do
            if result.winner == data.from then
              movePindianCard(data.fromCard, p)
              break
            end
          end
        else
          local result = data.results[p]
          if result.winner == p then
            movePindianCard(result.toCard, p)
          end
        end

        if not p.dead and #room.draw_pile > 0 then
          --获得牌堆底开始第一张点数最小的牌
          local id = room.draw_pile[#room.draw_pile]
          local n = Fk:getCardById(id).number
          for i = #room.draw_pile-1, 1, -1 do
            local n1 = Fk:getCardById(room.draw_pile[i]).number
            if n1 < n then
              n = n1
              id = room.draw_pile[i]
            end
          end
          room:moveCardTo(id, Card.PlayerHand, p, Card.PlayerHand, shenduanl.name)
        end
      end
    end
  end,
})

return shenduanl
