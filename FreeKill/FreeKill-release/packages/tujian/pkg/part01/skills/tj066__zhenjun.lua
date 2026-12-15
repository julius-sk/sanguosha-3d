-- General: tj066__mouyujin (谋于禁)  Skill: tj066__zhenjun (镇军)
-- original
local skill = fk.CreateSkill {
  name = "tj066__zhenjun",
}

Fk:loadTranslationTable{
  ["tj066__zhenjun"] = "镇军",
  [":tj066__zhenjun"] = "准备阶段，你可以将至多三名角色的各一张手牌放置于其武将牌上，称为“伍”。若你有“伍”，黑色伤害牌对你无效，有“伍”的角色每回合首次使用伤害牌不可被响应且结算后摸两张牌。结束阶段，你可以令一名有“伍”的角色将手牌数调整为其体力值或区域内的总牌数调整为其体力上限。",

  ["tj066__wu"] = "伍",
  ["#tj066__zhenjun-choose"] = "镇军：你可以将至多三名角色的各一张手牌置于其武将牌上，称为“伍”",
  ["#tj066__zhenjun-card"] = "镇军：选择 %dest 的一张手牌作为“伍”",
  ["#tj066__zhenjun-adjust"] = "镇军：你可以令一名有“伍”的角色调整手牌数或区域内的牌数",
  ["tj066__zhenjun_hand"] = "将手牌数调整为体力值",
  ["tj066__zhenjun_area"] = "将区域内的总牌数调整为体力上限",
  ["#tj066__zhenjun-choice"] = "镇军：请选择令 %dest 调整的方式",
}

local pile = "tj066__wu"

-- Start phase: put hand cards as "wu".  Finish phase: adjust cards of a player with "wu".
skill:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(skill.name) then return end
    local room = player.room
    if player.phase == Player.Start then
      return table.find(room.alive_players, function(p) return not p:isKongcheng() end) ~= nil
    elseif player.phase == Player.Finish then
      return table.find(room.alive_players, function(p) return #p:getPile(pile) > 0 end) ~= nil
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player.phase == Player.Start then
      local tos = room:askToChoosePlayers(player, {
        targets = table.filter(room.alive_players, function(p) return not p:isKongcheng() end),
        min_num = 1,
        max_num = 3,
        skill_name = skill.name,
        prompt = "#tj066__zhenjun-choose",
        cancelable = true,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        event:setCostData(self, { tos = tos })
        return true
      end
    else
      local tos = room:askToChoosePlayers(player, {
        targets = table.filter(room.alive_players, function(p) return #p:getPile(pile) > 0 end),
        min_num = 1,
        max_num = 1,
        skill_name = skill.name,
        prompt = "#tj066__zhenjun-adjust",
        cancelable = true,
      })
      if #tos > 0 then
        event:setCostData(self, { tos = tos })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos
    if player.phase == Player.Start then
      for _, to in ipairs(tos) do
        if player.dead then return end
        if not to.dead and not to:isKongcheng() then
          local id
          if to == player then
            id = room:askToCards(player, {
              min_num = 1,
              max_num = 1,
              include_equip = false,
              skill_name = skill.name,
              prompt = "#tj066__zhenjun-card::" .. to.id,
              cancelable = false,
            })[1]
          else
            id = room:askToChooseCard(player, {
              target = to,
              flag = "h",
              skill_name = skill.name,
              prompt = "#tj066__zhenjun-card::" .. to.id,
            })
          end
          if id then
            to:addToPile(pile, id, true, skill.name, player)
          end
        end
      end
    else
      local to = tos[1]
      local choice = room:askToChoice(player, {
        choices = { "tj066__zhenjun_hand", "tj066__zhenjun_area" },
        skill_name = skill.name,
        prompt = "#tj066__zhenjun-choice::" .. to.id,
      })
      if choice == "tj066__zhenjun_hand" then
        local n = to.hp - to:getHandcardNum()
        if n > 0 then
          to:drawCards(n, skill.name)
        elseif n < 0 then
          room:askToDiscard(to, {
            min_num = -n,
            max_num = -n,
            include_equip = false,
            skill_name = skill.name,
            cancelable = false,
          })
        end
      else
        local n = to.maxHp - #to:getCardIds("hej")
        if n > 0 then
          to:drawCards(n, skill.name)
        elseif n < 0 then
          room:askToDiscard(to, {
            min_num = -n,
            max_num = -n,
            include_equip = true,
            skill_name = skill.name,
            cancelable = false,
          })
        end
      end
    end
  end,
})

-- While you have "wu", black damage cards have no effect on you.
skill:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:hasSkill(skill.name) and #player:getPile(pile) > 0 and
      data.card.is_damage_card and data.card.color == Card.Black
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.nullified = true
  end,
})

-- The first damage card used each turn by a player with "wu" cannot be responded to...
skill:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(skill.name) and target and #target:getPile(pile) > 0 and data.card.is_damage_card then
      local events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        return e.data.from == target and e.data.card.is_damage_card
      end, Player.HistoryTurn)
      return #events > 0 and events[1].data == data
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data.disresponsiveList = table.simpleClone(player.room.players)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj066__zhenjun = data.extra_data.tj066__zhenjun or {}
    table.insertIfNeed(data.extra_data.tj066__zhenjun, player.id)
  end,
})

-- ...and its user draws two cards after it resolves.
skill:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not target.dead and data.extra_data and data.extra_data.tj066__zhenjun and
      data.extra_data.tj066__zhenjun[1] == player.id
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    target:drawCards(2, skill.name)
  end,
})

-- AI：准备阶段把“伍”放在自己和队友身上（伍是增益：伤害牌不可响应+摸两张，自己有伍还免疫黑色伤害牌），不给敌人；
-- 自己出的那张选最不值钱的手牌。结束阶段：队友选能多摸的调整方式，敌人选弃得多的方式，净收益为正才发动。
local function adjustDelta(to, choice)
  if choice == "tj066__zhenjun_hand" then return to.hp - to:getHandcardNum() end
  return to.maxHp - #to:getCardIds("hej")
end
local function adjustPlan(ai, to)
  local best, best_v
  for _, c in ipairs({ "tj066__zhenjun_hand", "tj066__zhenjun_area" }) do
    local d = adjustDelta(to, c)
    local v = ai:isFriend(to) and d or -d
    if best_v == nil or v > best_v then best, best_v = c, v end
  end
  return best, best_v
end

skill:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local data = ai.data[4]
    local targets = ai:getEnabledTargets()
    if data.num == 3 then
      local res = {}
      for _, p in ipairs(targets) do
        if ai:isFriend(p) and #res < 3 then table.insert(res, p) end
      end
      return res, #res
    end
    local best, best_v = nil, 0
    for _, p in ipairs(targets) do
      local _, v = adjustPlan(ai, p)
      if v > best_v then best, best_v = p, v end
    end
    return best and { best } or {}, best_v
  end,
})

skill:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 0
  end,
})

skill:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local id = tonumber(((ai.data[6] or ""):split("::"))[2] or "")
    local to = id and ai.room:getPlayerById(id)
    if not to then return { ai.data[1][1] }, 0 end
    local c = adjustPlan(ai, to)
    return { c }, 1
  end,
})

return skill
