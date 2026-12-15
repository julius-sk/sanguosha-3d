-- 谋王基 (tj041__mouwangji) / 巧战 (tj041__qiaozhan)
-- original (rhyme handling modelled on mini/pkg/mini_extreme/skills/beijia.lua, GPL-3.0)

local tj041__qiaozhan = fk.CreateSkill {
  name = "tj041__qiaozhan",
  tags = { Skill.Rhyme },
}

Fk:loadTranslationTable{
  ["tj041__qiaozhan"] = "巧战",
  [":tj041__qiaozhan"] = "韵律技，出牌阶段限一次，平：当你的手牌数是偶数时，你可以将一张非基本牌当【随机应变】使用；仄：当你的手牌为奇数时，你可以将一张基本牌当【声东击西】使用。转韵：当你对本回合未发动“奇制”的角色发动“奇制”后。",

  ["#tj041__qiaozhan-level"] = "巧战（平）：将一张非基本牌当【随机应变】（视为你本回合使用或打出的上一张基本牌或普通锦囊牌）使用",
  ["#tj041__qiaozhan-oblique"] = "巧战（仄）：将一张基本牌当【声东击西】使用",
}

-- 【随机应变】 counts as the last basic / normal trick card you used or played this turn.
-- We track that name ourselves so the skill does not depend on the card package being loaded.
local LAST = "tj041__qiaozhan_last-turn"

local function isLevel(player)
  return player:getSwitchSkillState(tj041__qiaozhan.name, false) == fk.SwitchYang
end

local function targetName(player)
  if isLevel(player) then
    local name = player:getMark(LAST)
    if type(name) == "string" and Fk.all_card_types[name] then
      return name
    end
  elseif Fk.all_card_types["diversion"] then
    return "diversion"
  end
end

tj041__qiaozhan:addEffect("viewas", {
  anim_type = "control",
  prompt = function(self, player)
    return isLevel(player) and "#tj041__qiaozhan-level" or "#tj041__qiaozhan-oblique"
  end,
  card_filter = function(self, player, to_select, selected)
    if #selected > 0 then return false end
    local card = Fk:getCardById(to_select)
    if isLevel(player) then
      return card.type ~= Card.TypeBasic
    else
      return card.type == Card.TypeBasic
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local name = targetName(player)
    if not name then return end
    local c = Fk:cloneCard(name)
    c.skillName = tj041__qiaozhan.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_play = function(self, player)
    if player:usedSkillTimes(tj041__qiaozhan.name, Player.HistoryPhase) > 0 or targetName(player) == nil then
      return false
    end
    local n = player:getHandcardNum()
    if isLevel(player) then
      return n % 2 == 0
    else
      return n % 2 == 1
    end
  end,
  enabled_at_response = Util.FalseFunc,
})

local spec = {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj041__qiaozhan.name, true) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, LAST, data.card.name)
  end,
}
tj041__qiaozhan:addEffect(fk.PreCardUse, spec)
tj041__qiaozhan:addEffect(fk.PreCardRespond, spec)

-- AI：试最不值钱的两张可用牌，推演转化后的牌对各种目标组合的收益，减去一张牌的代价（约 40）。
-- 【声东击西】没有卡牌 AI，推演收益为 0（且其中“交给谁”由引擎随机选），所以仄韵实际上不会用。
tj041__qiaozhan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return end
    local player = ai.player
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        local cost = 40 + ai:getCardValue(id, "keep_value") * 5
        for targets in self:searchTargetSelections(ai) do
          local tos = targets
          if #tos == 0 and ai:okButtonEnabled() then tos = card:getDefaultTarget(player) end
          if #tos > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = tos, card = card }
            end) - cost
            if v > best_val then best, best_val = { { id }, targets }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best, best_val
  end,
})

return tj041__qiaozhan
