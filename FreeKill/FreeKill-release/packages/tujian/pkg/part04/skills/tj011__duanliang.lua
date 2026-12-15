-- General: 界徐晃 (tj011__jiexuhuang) / Skill: 断粮
-- 原创实现。判断：
--   * 「失去的一张牌进入弃牌堆后」：你的手牌或装备区的牌因任何原因进入弃牌堆（使用、打出、弃置等）后都算；
--     一次失去多张时逐张询问；每轮红色、黑色各限一次（无色牌不能发动）；
--   * 「本回合未造成过伤害」按发动时判断，不限于你的回合。
local duanliang = fk.CreateSkill {
  name = "tj011__duanliang",
}

Fk:loadTranslationTable{
  ["tj011__duanliang"] = "断粮",
  [":tj011__duanliang"] = "每轮每种颜色的牌各限一次，当你失去的一张牌进入弃牌堆后，你可以将其当一张【兵粮寸断】使用。若你本回合未造成过伤害，你使用【兵粮寸断】无距离限制。",

  ["#tj011__duanliang-use"] = "断粮：你可以将%arg当【兵粮寸断】使用",
}

-- 「本回合造成过伤害」记在回合标记上：下面的距离修正（targetmod）也在客户端算，客户端的 Player 没有 room/logic，
-- 不能查事件记录（games 2026-12-13：曾在客户端报 player.room 为 nil，房间协程崩溃）。
local DMG = "tj011__duanliang_dmg-turn"
local function noDamage(player)
  return player:getMark(DMG) == 0
end

duanliang:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark(DMG) == 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, DMG, 1)
  end,
})

-- 回合中途获得此技能：补记本回合是否已造成过伤害
duanliang:addAcquireEffect(function(self, player)
  local room = player.room
  if #room.logic:getActualDamageEvents(1, function(e)
    return e.data.from == player
  end, Player.HistoryTurn) > 0 then
    room:setPlayerMark(player, DMG, 1)
  end
end)

duanliang:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(duanliang.name) then return false end
    local used = player:getTableMark("tj011__duanliang-round")
    for _, move in ipairs(data) do
      if move.from == player and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            table.contains(player.room.discard_pile, info.cardId) then
            local color = Fk:getCardById(info.cardId).color
            if color ~= Card.NoColor and not table.contains(used, color) then return true end
          end
        end
      end
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.from == player and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    for _, id in ipairs(ids) do
      if not player:hasSkill(duanliang.name) or player.dead then break end
      local color = Fk:getCardById(id).color
      if table.contains(room.discard_pile, id) and color ~= Card.NoColor and
        not table.contains(player:getTableMark("tj011__duanliang-round"), color) then
        event:setCostData(self, { id = id })
        self:doCost(event, target, player, data)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local id = event:getCostData(self).id
    local use = player.room:askToUseVirtualCard(player, {
      name = "supply_shortage",
      subcards = { id },
      skill_name = duanliang.name,
      prompt = "#tj011__duanliang-use:::" .. Fk:getCardById(id):toLogString(),
      cancelable = true,
      skip = true,
      extra_data = { bypass_distances = noDamage(player) },
    })
    if use then
      event:setCostData(self, { id = id, use = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local dat = event:getCostData(self)
    player.room:addTableMark(player, "tj011__duanliang-round", Fk:getCardById(dat.id).color)
    player.room:useCard(dat.use)
  end,
})

-- 本回合未造成过伤害：【兵粮寸断】无距离限制
duanliang:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return player:hasSkill(duanliang.name) and card and card.trueName == "supply_shortage" and noDamage(player)
  end,
})

-- AI：失去的牌已经进了弃牌堆，当【兵粮寸断】用是白给的。askToUseVirtualCard 走 virtual_viewas，
-- 引擎先找到这里：挑判定区还没有【兵粮寸断】的敌人，手牌少的优先（更依赖摸牌）；没有就不用。
duanliang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      if ai.command == "AskForUseActiveSkill" then
        local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
        if aux then return aux:think(ai) end
      end
      return nil
    end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and not p:hasDelayedTrick("supply_shortage") and
        (not best or p:getHandcardNum() < best:getHandcardNum()) then
        best = p
      end
    end
    if not best then return nil end
    return { {}, { best } }, 100
  end,
})

return duanliang
