-- General: tj220__mouzhuran (谋朱然)  Skill: 截路
-- original

local jielu = fk.CreateSkill {
  name = "tj220__jielu",
}

Fk:loadTranslationTable{
  ["tj220__jielu"] = "截路",
  [":tj220__jielu"] = "出牌阶段或当你受到伤害后，你可以重置一名角色并弃置其一张牌，然后若此回合下一次进入弃牌堆的牌点数大于此弃牌，你对其造成1点火焰伤害。",

  ["#tj220__jielu"] = "截路：重置一名处于连环状态的角色并弃置其一张牌",
  ["#tj220__jielu-choose"] = "截路：你可以重置一名处于连环状态的角色并弃置其一张牌",
  ["@@tj220__jielu-turn"] = "截路",
}

---@param room Room
---@param player ServerPlayer
---@param to ServerPlayer
local function doJielu(room, player, to)
  to:setChainState(false)
  if player.dead or to.dead or to:isNude() then return end
  local id
  if to == player then
    local ids = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = jielu.name,
      cancelable = false,
      skip = true,
    })
    id = ids[1]
  else
    id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = jielu.name,
    })
  end
  if not id then return end
  local number = Fk:getCardById(id).number
  room:throwCard(id, jielu.name, to, player)
  if player.dead then return end
  -- only meaningful inside a turn
  if room.logic:getCurrentEvent():findParent(GameEvent.Turn, true) == nil then return end
  room:addTableMark(player, "tj220__jielu-turn", { to.id, number })
  if not to.dead then
    room:setPlayerMark(to, "@@tj220__jielu-turn", 1)
  end
end

jielu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj220__jielu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p.chained
    end) ~= nil
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select.chained
  end,
  on_use = function(self, room, effect)
    doJielu(room, effect.from, effect.tos[1])
  end,
})

jielu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jielu.name) and
      table.find(player.room.alive_players, function(p)
        return p.chained
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = jielu.name,
      min_num = 1,
      max_num = 1,
      targets = table.filter(room.alive_players, function(p)
        return p.chained
      end),
      prompt = "#tj220__jielu-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    doJielu(player.room, player, event:getCostData(self).tos[1])
  end,
})

-- the next card(s) entering the discard pile this turn
jielu:addEffect(fk.AfterCardsMove, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if #player:getTableMark("tj220__jielu-turn") == 0 then return false end
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and #move.moveInfo > 0 then
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local records = player:getTableMark("tj220__jielu-turn")
    room:setPlayerMark(player, "tj220__jielu-turn", 0)
    local max_number = 0
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          max_number = math.max(max_number, Fk:getCardById(info.cardId).number)
        end
      end
    end
    local tos = {}
    for _, record in ipairs(records) do
      local to = room:getPlayerById(record[1])
      room:setPlayerMark(to, "@@tj220__jielu-turn", 0)
      if max_number > record[2] and not to.dead then
        table.insertIfNeed(tos, to)
      end
    end
    room:sortByAction(tos)
    for _, to in ipairs(tos) do
      if not to.dead then
        room:doIndicate(player, { to })
        room:damage{
          from = (not player.dead) and player or nil,
          to = to,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = jielu.name,
        }
      end
    end
  end,
})

-- 只对横置的敌人用（拆其一张牌，后续可能有火伤）；有牌的优先
local function jieluTarget(ai, targets)
  local best
  for _, p in ipairs(targets) do
    if ai:isEnemy(p) and not p:isNude() and (best == nil or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
  end
  return best
end
jielu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local to = jieluTarget(ai, ai:getEnabledTargets())
    if not to then return nil end
    return { {}, { to } }, 80
  end,
})
jielu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local to = jieluTarget(ai, ai:getEnabledTargets())
    if not to then return {}, 0 end
    return { to }, 1
  end,
})

return jielu
