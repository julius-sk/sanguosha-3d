local kegou = fk.CreateSkill{
  name = "kegou",
}

Fk:loadTranslationTable{
  ["kegou"] = "克构",
  [":kegou"] = "出牌阶段开始时或你使用或打出过牌的回合结束时，你可以与一名其他角色拼点，"..
  "若你赢，你获得牌堆中最小的两个点数的牌各一张；若你没赢，其可以视为对你使用一张【杀】，然后你可以继续重复此流程。",

  ["#kegou-choose"] = "克构：与一名角色拼点，若赢你获得两张牌，若没赢其视为对你使用【杀】并可重复拼点流程",
  ["#kegou-slash"] = "克构：是否视为对%dest使用【杀】",

  ["$kegou1"] = "承父手中剑，欲复斩蛇龙！",
  ["$kegou2"] = "夷陵烬落，化作三千西陵雪。",
}

---@type TrigSkelSpec<TurnFunc>
local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player.room.alive_players, function(p)
      return player:canPindian(p)
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = kegou.name,
      prompt = "#kegou-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local skillName = kegou.name
    while true do
      local pindian = player:pindian({ to }, skillName)
      if player.dead then return end
      if pindian.results[to].winner == player then
        --检索逻辑：先从牌堆底开始找到第一张点数最小的牌，
        --再从这张牌开始继续检索点数第二小的牌（检索到顶则继续从牌堆底检索到第一张的位置）
        local function findTwoMinCardFromDrawPile()
          local dp, n = room.draw_pile, #room.draw_pile
          if n < 2 then return dp end
          local card_num = {}
          local min1, idx1, allSame, base = math.huge, nil, true, nil
          for i = n, 1, -1 do
            local num = Fk:getCardById(dp[i]).number
            card_num[i] = num
            base = base or num
            if num ~= base then allSame = false end
            if num < min1 then min1, idx1 = num, i end
          end
          if allSame then return {dp[idx1]} end
          local min2, idx2, cur = math.huge, nil, idx1 - 1
          for _ = 1, n-1 do
            cur = cur < 1 and n or cur
            local num = card_num[cur]
            if num > min1 and num < min2 then min2, idx2 = num, cur end
            cur = cur - 1
          end
          return {dp[idx1], dp[idx2]}
        end
        local cards = findTwoMinCardFromDrawPile()
        if #cards > 0 then
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, skillName, nil, false, player)
        end
        return
      else
        --必须对方存活才能继续处理
        if to.dead then return end
        local slash = Fk:cloneCard("slash", nil, nil, skillName)
        if to:canUseTo(slash, player, { bypass_distances = true, bypass_times = true }) and
          room:askToSkillInvoke(to, {
            skill_name = skillName,
            prompt = "#kegou-slash::".. player.id
          }) then
          room:useCard {
            from = to,
            card = slash,
            tos = { player },
            extraUse = true
          }
          if player.dead then return end
        end
        if player:isKongcheng() then return end
        local tos = table.filter(player.room.alive_players, function(p)
          return player:canPindian(p)
        end)
        if #tos == 0 then return end
        tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = tos,
          skill_name = skillName,
          prompt = "#kegou-choose",
          cancelable = true,
        })
        if #tos == 0 then return end
        to = tos[1]
      end
    end
  end,
}

kegou:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kegou.name) and target.phase == Player.Play and
      not player:isKongcheng() and
      table.find(player.room.alive_players, function(p)
        return player:canPindian(p)
      end)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

kegou:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(kegou.name) and
      not player:isKongcheng() and
      table.find(player.room.alive_players, function(p)
        return player:canPindian(p)
      end) then
      if #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        return e.data.from == player
      end, Player.HistoryTurn) > 0 then
        return true
      end
      if #player.room.logic:getEventsOfScope(GameEvent.RespondCard, 1, function(e)
        return e.data.from == player
      end, Player.HistoryTurn) > 0 then
        return true
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return kegou
