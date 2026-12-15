-- 魔周瑜 (tj186__mozhouyu) / 灭虢 (tj186__mieguo)
-- original

local tj186__mieguo = fk.CreateSkill {
  name = "tj186__mieguo",
  tags = { Skill.Quest },
}

Fk:loadTranslationTable{
  ["tj186__mieguo"] = "灭虢",
  [":tj186__mieguo"] = "使命技，额定回合结束后，你可以获得一名其他角色至多三张牌并令其指定等量名角色，然后你执行一个不能对其指定角色使用牌的额外回合。失败：若此额外回合你未使用过牌，你减1点体力上限。",

  ["#tj186__mieguo-choose"] = "灭虢：你可以获得一名其他角色至多三张牌，其指定等量名角色，然后你执行一个不能对这些角色使用牌的额外回合",
  ["#tj186__mieguo-protect"] = "灭虢：请指定%arg名角色，%src 的额外回合内不能对这些角色使用牌",
  ["@@tj186__mieguo"] = "灭虢",
}

tj186__mieguo:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj186__mieguo.name) and
      player:getQuestSkillState(tj186__mieguo.name) == nil and
      not player:insideExtraTurn() and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end),
      min_num = 1,
      max_num = 1,
      prompt = "#tj186__mieguo-choose",
      skill_name = tj186__mieguo.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = room:askToChooseCards(player, {
      target = to,
      min = 1,
      max = 3,
      flag = "he",
      skill_name = tj186__mieguo.name,
    })
    if #cards == 0 then return end
    room:obtainCard(player, cards, false, fk.ReasonPrey, player, tj186__mieguo.name)
    if player.dead then return end
    local protected = {}
    if not to.dead then
      local n = math.min(#cards, #room.alive_players)
      local chosen = room:askToChoosePlayers(to, {
        targets = room.alive_players,
        min_num = n,
        max_num = n,
        prompt = "#tj186__mieguo-protect:" .. player.id .. "::" .. n,
        skill_name = tj186__mieguo.name,
        cancelable = false,
      })
      if #chosen < n then
        -- fall back to a legal default on timeout
        chosen = table.slice(room.alive_players, 1, n + 1)
      end
      protected = table.map(chosen, Util.IdMapper)
      for _, p in ipairs(chosen) do
        room:addTableMarkIfNeed(p, "@@tj186__mieguo", player.id)
      end
    end
    room:setPlayerMark(player, "tj186__mieguo_protected", protected)
    player:gainAnExtraTurn(true, tj186__mieguo.name)
  end,
})

tj186__mieguo:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and to and card and from:getCurrentExtraTurnReason() == tj186__mieguo.name and
      table.contains(from:getTableMark("tj186__mieguo_protected"), to.id)
  end,
})

-- end of the extra turn: clean up and check the quest
tj186__mieguo:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getCurrentExtraTurnReason() == tj186__mieguo.name
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj186__mieguo_protected", 0)
    for _, p in ipairs(room.players) do
      room:removeTableMark(p, "@@tj186__mieguo", player.id)
    end
    if player.dead or not player:hasSkill(tj186__mieguo.name, true) or
      player:getQuestSkillState(tj186__mieguo.name) ~= nil then return end
    local used = #room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      return e.data.from == player
    end, Player.HistoryTurn) > 0
    if not used then
      -- quest failed
      room:updateQuestSkillState(player, tj186__mieguo.name, true)
      room:changeMaxHp(player, -1)
    end
  end,
})

-- AI：
--  * 发动者：选牌最多的敌人，拿满三张（装备优先），换一个额外回合；没有敌人有牌就不发动。
--  * 被选的角色指定受保护角色：先保护自己和队友，再保护魔周瑜本人，最后才是其他人。
tj186__mieguo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local targets = ai:getEnabledTargets()
    if prompt:find("#tj186__mieguo-protect", 1, true) then
      local parts = prompt:split(":")
      local src = tonumber(parts[2])
      local n = tonumber(parts[4]) or 1
      local function rank(p)
        if ai:isFriend(p) then return p == ai.player and 0 or 1 end
        if p.id == src then return 2 end
        return 3
      end
      table.sort(targets, function(a, b) return rank(a) < rank(b) end)
      return table.slice(targets, 1, n + 1), 1
    end
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

tj186__mieguo:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data
    local ids = {}
    for _, area in ipairs(ai.data.data) do
      if area[1] == "$Equip" then
        for _, id in ipairs(area[2]) do table.insert(ids, 1, id) end
      else
        for _, id in ipairs(area[2]) do table.insert(ids, id) end
      end
    end
    return table.slice(ids, 1, math.min(ex.max or 3, #ids) + 1), 1
  end,
})

return tj186__mieguo
