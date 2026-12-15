-- General: 界张昭&张纮 (tj206__jiezhangzhaozhanghong)
-- Skill: 直谏 (tj206__zhijian)
-- adapted from ol/pkg/ol_ex/skills/zhijian.lua (active part); premeditate via packages/utility

local zhijian = fk.CreateSkill{
  name = "tj206__zhijian",
}

Fk:loadTranslationTable{
  ["tj206__zhijian"] = "直谏",
  [":tj206__zhijian"] = "当与你同势力的角色于出牌阶段使用装备牌时，你可以令其摸一张牌。出牌阶段，你可以将一张装备牌置入其他角色的装备区（替换原装备）并获得一个阴阳鱼。弃牌阶段，你可以将你弃置的任意数量的牌为你和你本轮发动过“固政”的角色蓄谋。",

  ["#tj206__zhijian"] = "直谏：将一张装备牌置入其他角色的装备区（替换原装备），获得一个阴阳鱼",
  ["#tj206__zhijian-draw"] = "直谏：你可以令 %dest 摸一张牌",
  ["#tj206__zhijian-premeditate"] = "直谏：你可以将弃置的牌分配给你和本轮“固政”过的角色蓄谋",
}

-- premeditate (蓄谋) lives in the utility package; degrade gracefully if it is not installed
local ok, U = pcall(require, "packages.utility.utility")
if not ok then U = nil end

---@param player ServerPlayer
local function gainFish(player)
  local room = player.room
  room:addPlayerMark(player, "@tj02__yinyangfish", 1)
  if not player:hasSkill("tj02__yinyangfish&", true) then
    room:handleAddLoseSkills(player, "tj02__yinyangfish&", nil, false, true)
  end
end

zhijian:addEffect("active", {
  anim_type = "support",
  prompt = "#tj206__zhijian",
  card_num = 1,
  target_num = 1,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and #selected_cards == 1 and to_select ~= player and
      to_select:canMoveCardIntoEquip(selected_cards[1], true)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardIntoEquip(target, effect.cards[1], zhijian.name, true, player)
    if not player.dead then
      gainFish(player)
    end
  end,
})

zhijian:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhijian.name) and target and not target.dead and target.kingdom == player.kingdom and
      target.phase == Player.Play and data.card.type == Card.TypeEquip
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhijian.name,
      prompt = "#tj206__zhijian-draw::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    target:drawCards(1, zhijian.name)
  end,
})

---@param room Room
---@param player ServerPlayer
local function getDiscarded(room, player)
  local ids = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
    for _, move in ipairs(e.data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
  end, Player.HistoryPhase)
  return ids
end

zhijian:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return U ~= nil and target == player and player:hasSkill(zhijian.name) and player.phase == Player.Discard and
      not table.contains(player.sealedSlots, Player.JudgeSlot) and
      #getDiscarded(player.room, player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = getDiscarded(room, player)
    local targets = table.filter(room.alive_players, function(p)
      return (p == player or table.contains(player:getTableMark("tj206__guzheng-round"), p.id)) and
        not table.contains(p.sealedSlots, Player.JudgeSlot)
    end)
    if #targets == 0 then return end
    local list = room:askToYiji(player, {
      cards = cards,
      targets = targets,
      skill_name = zhijian.name,
      min_num = 0,
      max_num = #cards,
      prompt = "#tj206__zhijian-premeditate",
      expand_pile = cards,
      cancelable = true,
      skip = true,
    })
    for _, ids in pairs(list) do
      if #ids > 0 then
        event:setCostData(self, { extra_data = list })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local list = event:getCostData(self).extra_data
    for _, p in ipairs(room:getAlivePlayers()) do
      local ids = list[p.id]
      if ids then
        for _, id in ipairs(ids) do
          if not p.dead and table.contains(room.discard_pile, id) and
            not table.contains(p.sealedSlots, Player.JudgeSlot) then
            U.premeditate(p, id, zhijian.name, player)
          end
        end
      end
    end
  end,
})

-- AI 出牌阶段：手里的装备牌若自己该栏已有装备（装不上/会顶掉），就放进对应栏空着的队友装备区，顺便得阴阳鱼。
-- 技能里的 askToYiji（弃牌阶段蓄谋）也会先找到这里，转交给那一层。
zhijian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    for _, id in ipairs(player:getCardIds("h")) do
      local card = Fk:getCardById(id)
      if card.type == Card.TypeEquip and player:getEquipment(card.sub_type) ~= nil then
        for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
          if ai:isFriend(p) and p:getEquipment(card.sub_type) == nil and p:canMoveCardIntoEquip(id, true) then
            return { { id }, { p } }, 60
          end
        end
      end
    end
    return nil
  end,
})

-- 同势力角色出牌阶段用装备：是队友就让其摸一张
zhijian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

-- 弃牌阶段蓄谋：只给自己/队友，只蓄谋能主动使用的牌（【闪】【无懈可击】除外的基本牌和锦囊牌）
local function zhijianPlan(ai)
  if ai.mem.zhijian ~= nil then return ai.mem.zhijian end
  local plan = false
  local to
  for _, p in ipairs(ai:getEnabledTargets()) do
    if p == ai.player then to = p break end
    if ai:isFriend(p) then to = to or p end
  end
  if to then
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local c = Fk:getCardById(id)
      return (c.type == Card.TypeBasic or c.type == Card.TypeTrick) and
        c.trueName ~= "jink" and c.trueName ~= "nullification"
    end)
    if #cards > 0 then plan = { to, cards } end
  end
  ai.mem.zhijian = plan
  return plan
end
zhijian:addAI(Fk.Ltk.AI.newYijiStrategy {
  choose_cards = function(self, ai)
    local plan = zhijianPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = zhijianPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return zhijian
