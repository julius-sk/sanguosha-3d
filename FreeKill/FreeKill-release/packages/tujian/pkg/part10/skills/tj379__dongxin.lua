-- General: 孙鸢 (tj379__sunyuan) / Skill: 恫心 (tj379__dongxin)
-- original
-- 取舍：
--   * 「你使用两张牌结算后」= 你每使用满两张牌（第 2、4、6…张）结算后检查一次，检查的是这两张里的第二张。
--   * 「牌名」按真名（trueName）算，火【杀】雷【杀】都算【杀】；使用数从本局开始统计（查事件记录）。
--   * 死亡时每种牌名从牌堆随机取一张；牌堆里没有就不取。
local dongxin = fk.CreateSkill {
  name = "tj379__dongxin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj379__dongxin"] = "恫心",
  [":tj379__dongxin"] = "锁定技，你使用两张牌结算后，若你是本局游戏使用其中第二张牌的牌名的牌数唯一最多的角色，你摸1张牌；你死亡时，令一名其他角色从牌堆获得你触发过此技能的每种牌名的牌各1张。",

  ["@$tj379__dongxin"] = "恫心",
  ["#tj379__dongxin-choose"] = "恫心：令一名其他角色从牌堆获得你触发过“恫心”的每种牌名的牌各一张",
}

local COUNT = "tj379__dongxin_count" -- 角色标记：已使用的牌数（只用来数「两张」）
local NAMES = "@$tj379__dongxin"     -- 角色标记：触发过的牌名

--- player 是否是本局使用 name 牌数唯一最多的角色
---@param room Room
---@param player ServerPlayer
---@param name string
local function uniqueMost(room, player, name)
  local counts = {}
  room.logic:getEventsOfScope(GameEvent.UseCard, 9999, function(e)
    local use = e.data
    if use.card.trueName == name and use.from then
      counts[use.from.id] = (counts[use.from.id] or 0) + 1
    end
    return false
  end, Player.HistoryGame)
  local mine = counts[player.id] or 0
  if mine == 0 then return false end
  for id, n in pairs(counts) do
    if id ~= player.id and n >= mine then return false end
  end
  return true
end

dongxin:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dongxin.name) and player:getMark(COUNT) % 2 == 0 and
      data.extra_data and data.extra_data.tj379__dongxin_second and
      uniqueMost(player.room, player, data.card.trueName)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, NAMES, data.card.trueName)
    player:drawCards(1, dongxin.name)
  end,
})

-- 数牌：在使用时计数，并把「这是第二张」记在这次使用上（结算中途又用了别的牌也不会数乱）
dongxin:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(dongxin.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, COUNT, 1)
    if player:getMark(COUNT) % 2 == 0 then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj379__dongxin_second = true
    end
  end,
})

dongxin:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dongxin.name, false, true) and
      #player:getTableMark(NAMES) > 0 and #player.room.alive_players > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj379__dongxin-choose",
      skill_name = dongxin.name,
      cancelable = false,
    })
    local to = tos[1] or targets[1]
    local ids = {}
    for _, name in ipairs(player:getTableMark(NAMES)) do
      local cards = table.filter(room.draw_pile, function(id)
        return Fk:getCardById(id).trueName == name
      end)
      if #cards > 0 then
        table.insert(ids, table.random(cards))
      end
    end
    if #ids > 0 then
      room:obtainCard(to, ids, true, fk.ReasonJustMove, to, dongxin.name)
    end
  end,
})

-- AI（锁定技，死亡时选人获得牌）：选手牌最少的友方，没有友方才选第一个。
dongxin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    best = best or targets[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return dongxin
