-- General: 谋荀攸 (tj023__mouxunyou) / Skill: 奇策
-- 原创实现。判断：
--   * 符合条件的手牌全部展示，然后逐张询问当普通锦囊使用（可以中途停止）；
--   * 每个普通锦囊牌名本轮只能因此法使用一次。
local qice = fk.CreateSkill {
  name = "tj023__qice",
}

Fk:loadTranslationTable{
  ["tj023__qice"] = "奇策",
  [":tj023__qice"] = "每名角色的回合结束时，若你手牌中有本回合非因使用进入弃牌堆的牌的同名牌，你可以展示这些牌然后依次将其当任意一张本轮未因此法使用过的普通锦囊牌使用。",

  ["#tj023__qice-invoke"] = "奇策：你可以展示 %arg 张牌，然后依次将其当普通锦囊牌使用",
  ["#tj023__qice-use"] = "奇策：将%arg当一张本轮未因此法使用过的普通锦囊牌使用",
}

local function matching(player)
  local room = player.room
  local names = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 999, function(e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
        for _, info in ipairs(move.moveInfo) do
          names[Fk:getCardById(info.cardId).trueName] = true
        end
      end
    end
  end, Player.HistoryTurn)
  return table.filter(player:getCardIds("h"), function(id) return names[Fk:getCardById(id).trueName] end)
end

qice:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qice.name) and #matching(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local ids = matching(player)
    if player.room:askToSkillInvoke(player, { skill_name = qice.name, prompt = "#tj023__qice-invoke:::" .. #ids }) then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = event:getCostData(self).cards
    player:showCards(ids)
    for _, id in ipairs(ids) do
      if player.dead then break end
      if table.contains(player:getCardIds("h"), id) then
        local used = player:getTableMark("tj023__qice_names-round")
        local names = table.filter(Fk:getAllCardNames("t"), function(n) return not table.contains(used, n) end)
        if #names == 0 then break end
        local use = room:askToUseVirtualCard(player, {
          name = names,
          subcards = { id },
          skill_name = qice.name,
          prompt = "#tj023__qice-use:::" .. Fk:getCardById(id):toLogString(),
          cancelable = true,
          skip = true,
          extra_data = { bypass_times = true },
        })
        if not use then break end
        room:addTableMarkIfNeed(player, "tj023__qice_names-round", use.card.name)
        room:useCard(use)
      end
    end
  end,
})

-- AI：总展示；每张牌（askToUseVirtualCard → virtual_viewas，先找到这里）在常用锦囊里模拟收益，
--     挑最高的牌名和目标，扣掉这张牌本身的价值后 ≤ 0 就停（不用）。不面板操作，直接返回牌名和目标。
qice:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

local qice_names = { "ex_nihilo", "snatch", "dismantlement", "duel", "fire_attack", "savage_assault",
  "archery_attack", "god_salvation", "amazing_grace", "iron_chain" }
qice:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local extra = ai.data[4] or {}
    local subs = extra.subcards or {}
    local cost = 0
    for _, id in ipairs(subs) do cost = cost + ai:getCardValue(id, "keep_value") end
    local best, best_val = nil, 30 + cost / 10
    for _, name in ipairs(qice_names) do
      if table.contains(extra.choices or {}, name) then
        local card = Fk:cloneCard(name)
        card:addSubcards(subs)
        card.skillName = self.skill_name
        local avail = card:getAvailableTargets(ai.player, extra)
        local sets, auto = {}, false
        if #avail > 0 then
          local n = card:getSkill(ai.player):getMinTargetNum(ai.player)
          if n == 0 then -- 无中、南蛮等：目标由引擎按默认补全，答复里不给目标
            sets, auto = { avail }, true
          elseif n == 1 then
            for _, p in ipairs(avail) do table.insert(sets, { p }) end
          end
        end
        for _, tos in ipairs(sets) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = tos, card = card }
          end)
          if v > best_val then best, best_val = { {}, auto and {} or tos, name }, v end
        end
      end
    end
    return best, best_val
  end,
})

return qice
