-- General: 谋甘宁 (tj184__mouganning) / Skill: 锦龙
-- 原创实现。判断：
--   * 「被你弃置」：弃置的执行者是你（弃自己的或弃别人的都算），每张装备牌摸一张；
--   * 「视为拥有这些牌的效果」：把武将牌上装备牌的装备技能作为锦龙的衍生技能给你；
--     同名效果只有一份；武器的攻击范围不是技能，所以自然拿不到。
local jinlong = fk.CreateSkill {
  name = "tj184__jinlong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj184__jinlong"] = "锦龙",
  [":tj184__jinlong"] = "锁定技，游戏开始时，你从牌堆随机将两张装备牌置于武将牌上。当一张装备牌被你弃置进入弃牌堆后，你将此牌置于武将牌上，并摸一张牌。你视为拥有这些牌的效果（相同效果无法叠加且无法获得攻击距离）。",

  ["tj184__jinlong_pile"] = "锦龙",
}

local PILE = "tj184__jinlong_pile"

local function sync(player)
  local room = player.room
  local want = {}
  if player:hasSkill(jinlong.name, true) then
    for _, id in ipairs(player:getPile(PILE)) do
      local card = Fk:getCardById(id)
      if card.type == Card.TypeEquip then
        for _, s in ipairs(card:getEquipSkills(player)) do table.insertIfNeed(want, s.name) end
      end
    end
  end
  local have = player:getTableMark("tj184__jinlong_skills")
  local changes = {}
  for _, n in ipairs(have) do
    if not table.contains(want, n) then table.insert(changes, "-" .. n) end
  end
  for _, n in ipairs(want) do
    if not table.contains(have, n) then table.insert(changes, n) end
  end
  room:setPlayerMark(player, "tj184__jinlong_skills", #want > 0 and want or 0)
  if #changes > 0 then
    room:handleAddLoseSkills(player, changes, jinlong.name, false, true)
  end
end

jinlong:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jinlong.name)
  end,
  on_use = function(self, event, target, player, data)
    local ids = player.room:getCardsFromPileByRule(".|.|.|.|.|equip", 2)
    if #ids > 0 then player:addToPile(PILE, ids, true, jinlong.name) end
  end,
})

jinlong:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(jinlong.name) then return false end
    local ids = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard and move.proposer == player then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId).type == Card.TypeEquip and
            player.room:getCardArea(info.cardId) == Card.DiscardPile then
            table.insert(ids, info.cardId)
          end
        end
      end
    end
    if #ids > 0 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local ids = event:getCostData(self).cards
    player:addToPile(PILE, ids, true, jinlong.name)
    if not player.dead then player:drawCards(#ids, jinlong.name) end
  end,
})

-- 武将牌上的装备牌变化时同步装备效果
jinlong:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    for _, move in ipairs(data) do
      if (move.to == player and move.toArea == Card.PlayerSpecial and move.specialName == PILE) then return true end
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromSpecialName == PILE then return true end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    sync(player)
  end,
})

jinlong:addAcquireEffect(function(self, player)
  sync(player)
end)

jinlong:addLoseEffect(function(self, player)
  sync(player)
end)

return jinlong
