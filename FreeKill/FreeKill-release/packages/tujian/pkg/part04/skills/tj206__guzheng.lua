-- General: 界张昭&张纮 (tj206__jiezhangzhaozhanghong)
-- Skill: 固政 (tj206__guzheng)
-- adapted from shzl/pkg/mountain/skills/guzheng.lua

local guzheng = fk.CreateSkill{
  name = "tj206__guzheng",
}

Fk:loadTranslationTable{
  ["tj206__guzheng"] = "固政",
  [":tj206__guzheng"] = "当其他角色的至少两张牌因弃置置入弃牌堆后，你可以令其获得其中一张牌且你可以获得剩余牌。",

  ["#tj206__guzheng-invoke"] = "固政：你可以令 %dest 获得其此次弃置的牌中的一张，然后你可以获得剩余牌",
  ["#tj206__guzheng-title"] = "固政：选择一张牌还给 %dest",
  ["tj206__guzheng_yes"] = "确定，获得剩余牌",
  ["tj206__guzheng_no"] = "确定，不获得剩余牌",
}

---@param room Room
---@param player ServerPlayer
---@param data MoveCardsData[]
---@return table<ServerPlayer, integer[]>
local function getDiscards(room, player, data)
  local list = {}
  for _, move in ipairs(data) do
    if move.from and move.from ~= player and move.moveReason == fk.ReasonDiscard and
      move.toArea == Card.DiscardPile then
      for _, info in ipairs(move.moveInfo) do
        if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
          table.contains(room.discard_pile, info.cardId) then
          list[move.from] = list[move.from] or {}
          table.insertIfNeed(list[move.from], info.cardId)
        end
      end
    end
  end
  return list
end

guzheng:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(guzheng.name) then
      for p, ids in pairs(getDiscards(player.room, player, data)) do
        if #ids >= 2 and not p.dead then
          return true
        end
      end
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local list = getDiscards(room, player, data)
    for _, p in ipairs(room:getAlivePlayers()) do
      if not player:hasSkill(guzheng.name) then break end
      local ids = list[p]
      if ids and not p.dead then
        ids = table.filter(ids, function(id)
          return table.contains(room.discard_pile, id)
        end)
        if #ids >= 2 then
          event:setCostData(self, { tos = { p }, cards = ids })
          self:doCost(event, target, player, data)
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local dat = event:getCostData(self)
    if player.room:askToSkillInvoke(player, {
      skill_name = guzheng.name,
      prompt = "#tj206__guzheng-invoke::"..dat.tos[1].id,
    }) then
      event:setCostData(self, { tos = dat.tos, cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    local all = table.simpleClone(dat.cards)
    room:addTableMarkIfNeed(player, "tj206__guzheng-round", to.id)
    local to_return, choice = room:askToChooseCardsAndChoice(player, {
      cards = all,
      choices = { "tj206__guzheng_yes", "tj206__guzheng_no" },
      skill_name = guzheng.name,
      prompt = "#tj206__guzheng-title::"..to.id,
      min_num = 1,
      max_num = 1,
    })
    local moveInfos = {}
    table.insert(moveInfos, {
      ids = to_return,
      to = to,
      toArea = Card.PlayerHand,
      moveReason = fk.ReasonJustMove,
      proposer = player,
      skillName = guzheng.name,
      moveVisible = true,
    })
    table.removeOne(all, to_return[1])
    if choice == "tj206__guzheng_yes" and #all > 0 then
      table.insert(moveInfos, {
        ids = all,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        proposer = player,
        skillName = guzheng.name,
        moveVisible = true,
      })
    end
    room:moveCards(table.unpack(moveInfos))
  end,
})

-- AI：队友总是发动（其拿回一张、自己拿剩余）；敌人只在弃了 ≥3 张时发动（自己拿到的比其多）。
-- 数不到弃牌数时按发动处理。
guzheng:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    if not to then return false end
    if ai:isFriend(to) then return true end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.MoveCards, true)
    if not e then return true end
    local n = 0
    for _, move in ipairs(e.data) do
      if move.from == to and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
        n = n + #move.moveInfo
      end
    end
    return n == 0 or n >= 3
  end,
})

return guzheng
