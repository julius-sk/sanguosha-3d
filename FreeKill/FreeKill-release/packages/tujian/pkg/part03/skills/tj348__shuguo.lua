-- General: tj348__zhanghuan (张奂)  Skill: 戍国
-- original

local shuguo = fk.CreateSkill {
  name = "tj348__shuguo",
}

Fk:loadTranslationTable{
  ["tj348__shuguo"] = "戍国",
  [":tj348__shuguo"] = "每回合结束时，你可以依次使用本回合因弃置而置入弃牌堆的牌直到你使用了其他角色弃置的牌。若你的手牌数不为全场唯一最多，每有一张本回合弃置的牌没有使用，你便摸一张牌（至多摸五张）。",

  ["#tj348__shuguo-invoke"] = "戍国：是否依次使用本回合因弃置而置入弃牌堆的牌？",
  ["#tj348__shuguo-use"] = "戍国：你可以使用其中一张牌（使用其他角色弃置的牌后停止）",
}

--- collect the cards discarded this turn that are still in the discard pile
---@param room Room
---@return integer[], table<integer, integer> @ card ids, and (card id -> id of the player who discarded it)
local function getDiscarded(room)
  local ids, owner = {}, {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if room:getCardArea(info.cardId) == Card.DiscardPile then
            table.insertIfNeed(ids, info.cardId)
            owner[info.cardId] = move.from and move.from.id or 0
          end
        end
      end
    end
    return false
  end, Player.HistoryTurn)
  return ids, owner
end

shuguo:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shuguo.name) then
      local ids = getDiscarded(player.room)
      return #ids > 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shuguo.name,
      prompt = "#tj348__shuguo-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local all_ids, owner = getDiscarded(room)
    local used = {}
    while not player.dead do
      local ids = table.filter(all_ids, function(id)
        return not table.contains(used, id) and room:getCardArea(id) == Card.DiscardPile
      end)
      if #ids == 0 then break end
      local use = room:askToUseRealCard(player, {
        pattern = ids,
        skill_name = shuguo.name,
        prompt = "#tj348__shuguo-use",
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
      if owner[id] ~= player.id then break end
    end
    if player.dead then return end
    if table.every(room:getOtherPlayers(player, false), function(p)
      return p:getHandcardNum() < player:getHandcardNum()
    end) then return end
    local n = math.min(5, #all_ids - #used)
    if n > 0 then
      player:drawCards(n, shuguo.name)
    end
  end,
})

-- AI：使用弃牌堆里的牌是可选的、摸牌是纯收益，总是发动。
shuguo:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 选用哪张牌：照引擎 userealcard_skill 的 AI 推演收益，但跳过图鉴【调虎离山】——它的 on_action 直接调
-- use.from:drawCards，推演时会真的摸牌（pkg/cards/skills/tj__lure_tiger.lua:31）。
shuguo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" or ai.data[1] ~= "userealcard_skill" then return nil end
    local ret, benefit = nil, 0
    for _, id in ipairs(ai:getEnabledCards()) do
      local card = Fk:getCardById(id)
      if card.skill.name ~= "tj__lure_tiger_skill" then
        ai:selectCard(id, true)
        for targets in self:searchTargetSelections(ai) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = targets, card = card }
          end)
          if v > benefit then ret, benefit = { { id }, targets or {} }, v end
        end
        ai:unSelectAllTargets()
        ai:selectCard(id, false)
      end
    end
    return ret, benefit
  end,
})

return shuguo
