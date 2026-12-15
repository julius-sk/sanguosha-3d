-- General: 李丰 (tj154__lifeng) / Skill: 输粮
-- original
local shuliang = fk.CreateSkill {
  name = "tj154__shuliang",
}

Fk:loadTranslationTable{
  ["tj154__shuliang"] = "输粮",
  [":tj154__shuliang"] = "一名角色的回合结束时，你可以交给任意名没有手牌的其他角色各一张牌。若此牌可以指定该角色自己为目标，其可以使用之。",
  ["#tj154__shuliang-give"] = "输粮：你可以交给任意名没有手牌的其他角色各一张牌",
  ["#tj154__shuliang-use"] = "输粮：你可以对自己使用%arg",
}

shuliang:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shuliang.name) and not player:isNude() and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return p:isKongcheng()
    end)
    local list = room:askToYiji(player, {
      targets = targets,
      cards = player:getCardIds("he"),
      min_num = 0,
      max_num = #targets,
      single_max = 1,
      skill_name = shuliang.name,
      prompt = "#tj154__shuliang-give",
      cancelable = true,
      skip = true,
    })
    local tos = {}
    local has = false
    for pid, ids in pairs(list) do
      if #ids > 0 then
        has = true
        table.insert(tos, room:getPlayerById(pid))
      end
    end
    if has then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos, list = list })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local list = event:getCostData(self).list
    local tos = event:getCostData(self).tos
    room:doYiji(list, player, shuliang.name)
    for _, p in ipairs(tos) do
      if not p.dead then
        local id = (list[p.id] or {})[1]
        if id and table.contains(p:getCardIds("h"), id) then
          local card = Fk:getCardById(id)
          if p:canUseTo(card, p, { bypass_times = true }) then
            room:askToUseRealCard(p, {
              pattern = { id },
              skill_name = shuliang.name,
              prompt = "#tj154__shuliang-use:::" .. card:toLogString(),
              extra_data = { exclusive_targets = { p.id }, bypass_times = true, extraUse = true },
              cancelable = true,
            })
          end
        end
      end
    end
  end,
})

-- AI：每次分配给一名还没拿到牌的空手队友一张最不值钱的牌（不给敌人，不给桃）
local function shuliangFriend(ai)
  local data = ai.data[4]
  for _, pid in ipairs(data.targets or {}) do
    local p = ai.room:getPlayerById(pid)
    if (data.residued_list[string.format("%d", pid)] or 0) > 0 and ai:isFriend(p) and not p.dead then
      return p
    end
  end
end
shuliang:addAI(Fk.Ltk.AI.newYijiStrategy {
  choose_cards = function(self, ai)
    if not shuliangFriend(ai) then return nil, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return nil, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
  choose_players = function(self, ai)
    local p = shuliangFriend(ai)
    if not p then return nil, 0 end
    return { p }, 1
  end,
})

return shuliang
