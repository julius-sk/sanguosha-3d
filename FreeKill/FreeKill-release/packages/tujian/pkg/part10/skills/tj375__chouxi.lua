-- General: 陈祗 (tj375__chenzhi) / Skill: 仇隙 (tj375__chouxi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/chouxi.lua (GPL-3.0)
local tj375__chouxi = fk.CreateSkill {
  name = "tj375__chouxi",
}

Fk:loadTranslationTable{
  ["tj375__chouxi"] = "仇隙",
  [":tj375__chouxi"] = "当你受到伤害后，你可视为使用一张无次数限制且牌名字数至多为X的伤害牌(X为本轮此技能发动的次数)。当你弃置手牌时，若弃置手牌数大于等于当前你剩余手牌数，你随机获得一张牌名字数至多为X的伤害牌且无次数限制。",

  ["#tj375__chouxi-use"] = "仇隙：你可以视为使用一张伤害牌",
  ["@@tj375__chouxi-inhand"] = "仇隙",

}

tj375__chouxi:addEffect(fk.Damaged, {
  anim_type = "offensive",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local names = table.filter(Fk:getAllCardNames("bt"), function (name)
      local card = Fk:cloneCard(name)
      return card.is_damage_card and card:getNameLength() <= 1 + player:usedSkillTimes(tj375__chouxi.name, Player.HistoryRound)
    end)
    local use = room:askToUseVirtualCard(player, {
      name = names,
      skill_name = tj375__chouxi.name,
      prompt = "#tj375__chouxi-use",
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

tj375__chouxi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj375__chouxi.name) then
      -- 牌面：弃置手牌数「大于等于」剩余手牌数（十周年原版是「大于」）
      local n = 0
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Player.Hand then
              n = n + 1
            end
          end
        end
      end
      return n > 0 and n >= player:getHandcardNum()
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    -- X 含本次发动（此时 usedSkillTimes 已计入本次）
    local x = math.max(1, player:usedSkillTimes(tj375__chouxi.name, Player.HistoryRound))
    for _, id in ipairs(room.draw_pile) do
      local card = Fk:getCardById(id)
      if card.is_damage_card and card:getNameLength() <= x then
        table.insert(cards, id)
      end
    end
    if #cards == 0 then
      for _, id in ipairs(room.discard_pile) do
        local card = Fk:getCardById(id)
        if card.is_damage_card and card:getNameLength() <= x then
          table.insert(cards, id)
        end
      end
    end
    if #cards > 0 then
      room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, tj375__chouxi.name, nil, false, player,
        "@@tj375__chouxi-inhand")
    end
  end,
})

tj375__chouxi:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and #Card:getIdList(data.card) == 1 and
      Fk:getCardById(Card:getIdList(data.card)[1], true):getMark("@@tj375__chouxi-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end
})
tj375__chouxi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card:getMark("@@tj375__chouxi-inhand") > 0
  end,
})

-- AI：受伤后视为使用伤害牌（virtual_viewas，多牌名）：手算每个牌名 × 目标的推演收益，取最大且为正者。
tj375__chouxi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then return nil end
    local player, extra = ai.player, ai.data[4] or {}
    local best, best_val = nil, 0
    for _, name in ipairs(extra.choices or {}) do
      local card = Fk:cloneCard(name)
      card.skillName = self.skill_name
      local options = {}
      local n = card:getSkill(player):getMinTargetNum(player)
      if n == 0 then
        options = { {} }
      elseif n == 1 then
        for _, p in ipairs(card:getAvailableTargets(player, extra)) do table.insert(options, { p }) end
      end
      for _, tos in ipairs(options) do
        local sim = #tos > 0 and tos or card:getDefaultTarget(player, extra)
        if #sim > 0 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = sim, card = card }
          end)
          if v > best_val then best, best_val = { {}, tos, name }, v end
        end
      end
    end
    return best, best_val
  end,
})

return tj375__chouxi
