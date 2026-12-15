-- General: 界马岱 (tj118__jiemadai) / Skill: 驭马
-- original（牌面见 docs/rules-glossary.md 的马岱「驭马」附注）
-- 判断（待用户确认）：
--   * 坐骑牌＝进攻马/防御马，X 数的是场上所有角色装备区里的坐骑牌；
--   * 「使用坐骑牌」摸两张；使用时牌从手牌移出不再另算「失去」（否则一张马摸四张）；
--   * 「失去区域内的坐骑牌」：手牌、装备区、判定区里的坐骑牌离开你的区域（含移到自己别的区域以外的任何地方）；
--     一次移动只摸两张，不按张数。
local yuma = fk.CreateSkill {
  name = "tj118__yuma",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj118__yuma"] = "驭马",
  [":tj118__yuma"] = "锁定技，你与其他角色的距离-X。(X为场上坐骑牌的数量且至少为1）。当你使用或失去区域内的坐骑牌时，你摸两张牌。",
}

local function isHorse(card)
  return card.sub_type == Card.SubtypeOffensiveRide or card.sub_type == Card.SubtypeDefensiveRide
end

local function horseCount()
  local n = 0
  for _, p in ipairs(Fk:currentRoom().alive_players) do
    for _, id in ipairs(p:getCardIds("e")) do
      if isHorse(Fk:getCardById(id)) then n = n + 1 end
    end
  end
  return math.max(n, 1)
end

yuma:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(yuma.name) and from ~= to then
      return -horseCount()
    end
  end,
})

yuma:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuma.name) and isHorse(data.card)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, yuma.name)
  end,
})

local AREAS = { Card.PlayerHand, Card.PlayerEquip, Card.PlayerJudge }

yuma:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(yuma.name) then return end
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason ~= fk.ReasonUse and
        not (move.to == player and table.contains(AREAS, move.toArea)) then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(AREAS, info.fromArea) and isHorse(Fk:getCardById(info.cardId)) then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, yuma.name)
  end,
})

return yuma
