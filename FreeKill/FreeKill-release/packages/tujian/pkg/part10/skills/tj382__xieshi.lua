-- General: 杨奉 (tj382__yangfeng) / Skill: 挟势 (tj382__xieshi)
-- adapted from tenyear/pkg/tenyear_mou/skills/xieshi.lua (GPL-3.0)
local tj382__xieshi = fk.CreateSkill {
  name = "tj382__xieshi",
}

Fk:loadTranslationTable{
  ["tj382__xieshi"] = "挟势",
  [":tj382__xieshi"] = "其他角色的结束阶段，若你的手牌数与本回合开始时不同，你可以视为使用一张本回合进入弃牌堆的基本牌或普通锦囊牌。",

  ["#tj382__xieshi-use"] = "挟势：你可以视为使用一张基本牌或单目标普通锦囊牌",

}

-- 本回合开始时你的手牌数，记成 { 数 }（0 是「未记录」，不能直接存数字）。
-- 以前存的是以角色对象为键的表，标记没记上时 getMark 返回 0，取下标就报错（games2 2026-12-13）。
local MARK = "tj382__xieshi-turn"

---@param player Player
---@return integer?
local function startNum(player)
  local mark = player:getMark(MARK)
  if type(mark) == "table" and type(mark[1]) == "number" then return mark[1] end
end

local function record(player)
  player.room:setPlayerMark(player, MARK, { player:getHandcardNum() })
end

tj382__xieshi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(tj382__xieshi.name) and target.phase == Player.Finish and
      startNum(player) ~= nil and player:getHandcardNum() ~= startNum(player) and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(player.room.discard_pile, info.cardId) then
                local card = Fk:getCardById(info.cardId)
                if card.type == Card.TypeBasic or (card:isCommonTrick() and not card.is_passive and not card.multiple_targets) then
                  return true
                end
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local names = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player.room.discard_pile, info.cardId) then
              local card = Fk:getCardById(info.cardId)
              if card.type == Card.TypeBasic or (card:isCommonTrick() and not card.is_passive and not card.multiple_targets) then
                table.insertIfNeed(names, card.name)
              end
            end
          end
        end
      end
    end, Player.HistoryTurn)
    local use = room:askToUseVirtualCard(player, {
      name = names,
      skill_name = tj382__xieshi.name,
      prompt = "#tj382__xieshi-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

tj382__xieshi:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tj382__xieshi.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    record(player)
  end,
})

tj382__xieshi:addAcquireEffect(function (self, player, is_start, src)
  if not is_start then record(player) end
end)

-- AI：技能里的 askToUseVirtualCard（virtual_viewas）找到这里：枚举可选牌名和单个目标（无需选目标的牌用默认目标），
-- 推演收益取最高；没有正收益就不用。
tj382__xieshi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local extra = ai.data[4] or {}
    local player = ai.player
    local best, best_v = nil, 0
    for _, name in ipairs(extra.choices or {}) do
      local card = Fk:cloneCard(name)
      card.skillName = tj382__xieshi.name
      local n = card.skill:getMinTargetNum(player)
      local cands = {}
      if n == 0 then
        local tos = card:getDefaultTarget(player, extra) or {}
        if #tos > 0 then cands = { { {}, tos } } end
      elseif n == 1 then
        for _, p in ipairs(card:getAvailableTargets(player, extra)) do
          table.insert(cands, { { p }, { p } })
        end
      end
      for _, c in ipairs(cands) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = player, tos = c[2], card = card }
        end)
        if v > best_v then best, best_v = { {}, c[1], name }, v end
      end
    end
    return best, best_v
  end,
})

return tj382__xieshi
