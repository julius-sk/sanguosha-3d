-- General: 宗预 (tj163__zongyu) / Skill: 承赏 (tj163__chengshang)
-- original
local tj163__chengshang = fk.CreateSkill {
  name = "tj163__chengshang",
}

Fk:loadTranslationTable{
  ["tj163__chengshang"] = "承赏",
  [":tj163__chengshang"] = "每回合结束时，你可以依次使用本回合非因使用而置入弃牌堆的牌直到你使用了非你弃置的牌。若你的手牌数不大于你装备区的空位数，你可以摸X张牌。(X为本回合未被你使用的非因使用而置入弃牌堆的牌）",

  ["#tj163__chengshang-invoke"] = "承赏：你可以依次使用本回合非因使用而置入弃牌堆的牌",
  ["#tj163__chengshang-use"] = "承赏：你可以使用其中一张牌（使用非你弃置的牌后停止）",
  ["#tj163__chengshang-draw"] = "承赏：你可以摸%arg张牌",
}

--- Cards put into the discard pile this turn not by being used.
---@return integer[], table<integer, boolean> @ ids still in the discard pile; whether each was discarded by player
local function getChengshangCards(room, player)
  local ids, mine = {}, {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
        for _, info in ipairs(move.moveInfo) do
          if table.insertIfNeed(ids, info.cardId) then
            mine[info.cardId] = (move.moveReason == fk.ReasonDiscard and move.proposer == player)
          end
        end
      end
    end
  end, Player.HistoryTurn)
  ids = table.filter(ids, function (id)
    return room:getCardArea(id) == Card.DiscardPile
  end)
  return ids, mine
end

tj163__chengshang:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj163__chengshang.name) then
      local ids = getChengshangCards(player.room, player)
      return #ids > 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj163__chengshang.name,
      prompt = "#tj163__chengshang-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local all_ids, mine = getChengshangCards(room, player)
    local used = {}
    while not player.dead do
      local ids = table.filter(all_ids, function (id)
        return not table.contains(used, id) and room:getCardArea(id) == Card.DiscardPile
      end)
      if #ids == 0 then break end
      local use = room:askToUseRealCard(player, {
        pattern = ids,
        skill_name = tj163__chengshang.name,
        prompt = "#tj163__chengshang-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
          expand_pile = ids,
        },
        cancelable = true,
      })
      if not use then break end
      local id = use.card:getEffectiveId()
      table.insert(used, id)
      if not mine[id] then break end
    end
    if player.dead then return end
    local x = #all_ids - #used
    local empty = #player:getAvailableEquipSlots() - #player:getCardIds("e")
    if x > 0 and player:getHandcardNum() <= empty and
      room:askToSkillInvoke(player, {
        skill_name = tj163__chengshang.name,
        prompt = "#tj163__chengshang-draw:::"..x,
      }) then
      player:drawCards(x, tj163__chengshang.name)
    end
  end,
})

-- AI: both asks (start using / draw X) are free; which card to use is decided by userealcard_skill's AI
tj163__chengshang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj163__chengshang
