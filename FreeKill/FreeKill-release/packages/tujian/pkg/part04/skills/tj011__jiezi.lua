-- General: 界徐晃 (tj011__jiexuhuang) / Skill: 截辎
-- 原创实现。判断：
--   * 前两句是锁定效果，对场上所有角色生效（只要界徐晃在场且有此技能）；
--   * 「弃置回合外获得的牌」：判定区有【兵粮寸断】的角色在自己回合外获得手牌后，立即弃置这些牌；
--   * 洗牌时：这些角色各失去1点体力，并把判定区的【兵粮寸断】置入弃牌堆；
--   * 后半段（跳过摸牌阶段后）虽在锁定技里，但牌面写「可以」，所以可以不发动。
local jiezi = fk.CreateSkill {
  name = "tj011__jiezi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj011__jiezi"] = "截辎",
  [":tj011__jiezi"] = "锁定技，判定区存在【兵粮寸断】的角色弃置回合外获得的牌，牌堆洗牌时所有场上存在【兵粮寸断】的角色失去一点体力并移去【兵粮寸断】。当一名角色跳过摸牌阶段后，你可以选择一名角色，其获得“辎”标记或摸一张牌。有“辎”的角色于其摸牌阶段结束后移除“辎”，然后执行一个额外的摸牌阶段。",

  ["#tj011__jiezi-choose"] = "截辎：你可以选择一名角色，其获得“辎”或摸一张牌",
  ["tj011__jiezi_mark"] = "获得“辎”",
  ["tj011__jiezi_draw"] = "摸一张牌",
  ["@@tj011__zi"] = "辎",
}

local function hasSS(p)
  return table.find(p:getCardIds("j"), function(id)
    local c = p:getVirtualEquip(id) or Fk:getCardById(id)
    return c.trueName == "supply_shortage"
  end) ~= nil
end

local function ssIds(p)
  return table.filter(p:getCardIds("j"), function(id)
    local c = p:getVirtualEquip(id) or Fk:getCardById(id)
    return c.trueName == "supply_shortage"
  end)
end

-- 判定区有【兵粮寸断】的角色弃置回合外获得的牌
jiezi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(jiezi.name) then return false end
    local room = player.room
    for _, move in ipairs(data) do
      if move.to and move.toArea == Card.PlayerHand and room.current ~= move.to and hasSS(move.to) and
        not move.to.dead then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(move.to:getCardIds("h"), info.cardId) then return true end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local map = {}
    for _, move in ipairs(data) do
      if move.to and move.toArea == Card.PlayerHand and room.current ~= move.to and hasSS(move.to) then
        map[move.to] = map[move.to] or {}
        for _, info in ipairs(move.moveInfo) do
          if table.contains(move.to:getCardIds("h"), info.cardId) then
            table.insertIfNeed(map[move.to], info.cardId)
          end
        end
      end
    end
    for _, p in ipairs(room:getAlivePlayers()) do
      local ids = map[p] and table.filter(map[p], function(id)
        return table.contains(p:getCardIds("h"), id) and not p:prohibitDiscard(id)
      end)
      if ids and #ids > 0 then
        room:doIndicate(player, { p })
        room:throwCard(ids, jiezi.name, p, p)
      end
    end
  end,
})

-- 牌堆洗牌时
jiezi:addEffect(fk.AfterDrawPileShuffle, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiezi.name) and table.find(player.room.alive_players, hasSS)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if hasSS(p) and not p.dead then
        room:loseHp(p, 1, jiezi.name)
        local ids = ssIds(p)
        if #ids > 0 then
          room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, jiezi.name)
        end
      end
    end
  end,
})

-- 跳过摸牌阶段后
jiezi:addEffect(fk.EventPhaseSkipped, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiezi.name) and data.phase == Player.Draw
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      skill_name = jiezi.name,
      prompt = "#tj011__jiezi-choose",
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
    local choice = room:askToChoice(player, {
      choices = { "tj011__jiezi_mark", "tj011__jiezi_draw" },
      skill_name = jiezi.name,
    })
    if choice == "tj011__jiezi_mark" then
      room:setPlayerMark(to, "@@tj011__zi", 1)
    else
      to:drawCards(1, jiezi.name)
    end
  end,
})

-- 有“辎”的角色摸牌阶段结束后：移除“辎”，执行一个额外的摸牌阶段（不需要徐晃仍在场）
jiezi:addEffect(fk.EventPhaseEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Draw and player:getMark("@@tj011__zi") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj011__zi", 0)
    player:gainAnExtraPhase(Player.Draw, jiezi.name)
  end,
})

-- AI：跳过摸牌阶段后，选一名队友：没有“辎”的给“辎”（下个摸牌阶段多摸一轮），已有的就让其摸一张。
-- 优先没有“辎”的队友，其次手牌最少的。
jiezi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then
        if not best or (p:getMark("@@tj011__zi") < best:getMark("@@tj011__zi")) or
          (p:getMark("@@tj011__zi") == best:getMark("@@tj011__zi") and p:getHandcardNum() < best:getHandcardNum()) then
          best = p
        end
      end
    end
    if not best then return {}, 0 end
    ai.tj011_jiezi_to = best -- 记在 AI 对象上（ai.mem 每次询问清空），接下来的选项询问要用
    return { best }, 100
  end,
})

jiezi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local to = ai.tj011_jiezi_to
    if to and to:getMark("@@tj011__zi") > 0 then return { "tj011__jiezi_draw" }, 1 end
    return { "tj011__jiezi_mark" }, 1
  end,
})

return jiezi
