-- General: 郝昭 (tj049__haozhao)
-- Skill: 坚城 (tj049__jiancheng)
-- original；置入装备区的写法照 part02/skills/tj235__rongjia.lua（源自 tenyear/pkg/tenyear_huicui/skills/huachang.lua，GPL-3.0）

local jiancheng = fk.CreateSkill {
  name = "tj049__jiancheng",
}

Fk:loadTranslationTable{
  ["tj049__jiancheng"] = "坚城",
  [":tj049__jiancheng"] = "每轮开始或出牌阶段限一次，你可以将一张手牌置于你的一个空余装备区内。每回合限一次，当你受到牌的伤害时，你可以将装备区一张与该牌牌名字数或花色相同的牌置入弃牌堆，然后防止此伤害。",

  ["#tj049__jiancheng"] = "坚城：将一张手牌置于你的一个空余装备栏内",
  ["#tj049__jiancheng-put"] = "坚城：你可以将一张手牌置于你的一个空余装备栏内",
  ["#tj049__jiancheng-slot"] = "坚城：选择放置的装备栏",
  ["#tj049__jiancheng-prevent"] = "坚城：你可以将装备区一张与%arg牌名字数或花色相同的牌置入弃牌堆，防止此伤害",
  ["tj049__jiancheng_active"] = "坚城",
}

-- 非装备牌（或放进别的栏位的装备牌）照贺齐「戎甲」/崔令仪「华裳」的做法：包成公共的空白装备
-- <栏位>__tj_blank（见 pkg/cards）放进空装备栏。它真的在装备区里，没有任何装备效果，五个栏位（含宝物栏）都能放。
local blank_names = {
  [Player.WeaponSlot] = "weapon__tj_blank",
  [Player.ArmorSlot] = "armor__tj_blank",
  [Player.OffensiveRideSlot] = "offensive_horse__tj_blank",
  [Player.DefensiveRideSlot] = "defensive_horse__tj_blank",
  [Player.TreasureSlot] = "treasure__tj_blank",
}

---@param player Player
---@return string[] @ names of empty equip slots that this skill can fill
local function emptySlots(player)
  local slots = {}
  for _, sub_type in ipairs({ Card.SubtypeWeapon, Card.SubtypeArmor, Card.SubtypeDefensiveRide,
    Card.SubtypeOffensiveRide, Card.SubtypeTreasure }) do
    if player:hasEmptyEquipSlot(sub_type) then
      table.insert(slots, Util.convertSubtypeAndEquipSlot(sub_type))
    end
  end
  return slots
end

---@param player Player
---@param id integer
---@param slot string
local function canPut(player, id, slot)
  return blank_names[slot] ~= nil and player:hasEmptyEquipSlot(Util.convertSubtypeAndEquipSlot(slot))
end

--- 放进对应栏位的装备牌按原样装备；其余牌包成空白装备
---@param room Room
---@param player ServerPlayer
---@param id integer
---@param slot string
local function putIntoSlot(room, player, id, slot)
  local sub_type = Util.convertSubtypeAndEquipSlot(slot)
  if not blank_names[slot] or not player:hasEmptyEquipSlot(sub_type) then return end
  local card = Fk:getCardById(id)
  if card.type == Card.TypeEquip and card.sub_type == sub_type then
    room:moveCardIntoEquip(player, id, jiancheng.name, true, player)
    return
  end
  local blank = Fk:cloneCard(blank_names[slot])
  blank:addSubcard(id)
  room:moveCardIntoEquip(player, blank, jiancheng.name, true, player)
end

jiancheng:addEffect("active", {
  anim_type = "defensive",
  prompt = "#tj049__jiancheng",
  card_num = 1,
  target_num = 0,
  interaction = function(self, player)
    return UI.ComboBox { choices = emptySlots(player) }
  end,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and
      not player:isKongcheng() and #emptySlots(player) > 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and
      self.interaction.data ~= nil and canPut(player, to_select, self.interaction.data)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local slot = self.interaction.data
    if not slot then return end
    putIntoSlot(room, player, effect.cards[1], slot)
  end,
})

-- helper used by the round start trigger: same selection as the active effect
jiancheng:addAuxActiveSkill("tj049__jiancheng_active", {
  card_num = 1,
  target_num = 0,
  interaction = function(self, player)
    return UI.ComboBox { choices = emptySlots(player) }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and
      self.interaction.data ~= nil and canPut(player, to_select, self.interaction.data)
  end,
})

jiancheng:addEffect(fk.RoundStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiancheng.name) and not player:isKongcheng() and #emptySlots(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "tj049__jiancheng_active",
      prompt = "#tj049__jiancheng-put",
      cancelable = true,
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local dat = event:getCostData(self)
    putIntoSlot(player.room, player, dat.cards[1], dat.choice)
  end,
})

---@param player Player
---@param card Card @ the damage card
---@return integer[]
local function matchedEquips(player, card)
  return table.filter(player:getCardIds("e"), function(id)
    local c = Fk:getCardById(id)
    return c:getNameLength() == card:getNameLength() or
      (card.suit ~= Card.NoSuit and c.suit == card.suit)
  end)
end

jiancheng:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiancheng.name) and data.card ~= nil and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      #matchedEquips(player, data.card) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = jiancheng.name,
      pattern = tostring(Exppattern{ id = matchedEquips(player, data.card) }),
      prompt = "#tj049__jiancheng-prevent:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCards({
      ids = event:getCostData(self).cards,
      from = player,
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonPutIntoDiscardPile,
      skillName = jiancheng.name,
      proposer = player,
    })
    data:preventDamage()
  end,
})

-- 放牌：装备牌放进对应空栏（等于装备上）；否则把最不值钱的非闪/桃/无懈手牌包成空白装备，
-- 栏位优先宝物、坐骑，最后武器、防具（以后还能换真装备）。手牌只剩一张时不放非装备牌。
local slot_order = { Player.TreasureSlot, Player.OffensiveRideSlot, Player.DefensiveRideSlot,
  Player.WeaponSlot, Player.ArmorSlot }
local keep_names = { "jink", "peach", "nullification" }
jiancheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 1,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj049__jiancheng_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local slots = emptySlots(player)
    local hand = player:getCardIds("h")
    -- 1. 手里的装备牌放进自己的栏位
    for _, id in ipairs(hand) do
      local c = Fk:getCardById(id)
      if c.type == Card.TypeEquip then
        local slot = Util.convertSubtypeAndEquipSlot(c.sub_type)
        if table.contains(slots, slot) and blank_names[slot] then
          ai.handler:update("Interaction", "1", "update", slot)
          return { { id }, {}, slot }, 50
        end
      end
    end
    -- 2. 不值钱的手牌包成空白装备
    if #hand < 2 then return end
    local slot = table.find(slot_order, function(s) return table.contains(slots, s) end)
    if not slot then return end
    local cards = table.filter(hand, function(id)
      local c = Fk:getCardById(id)
      return c.type ~= Card.TypeEquip and not table.contains(keep_names, c.trueName)
    end)
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    ai.handler:update("Interaction", "1", "update", slot)
    return { { cards[1] }, {}, slot }, 20
  end,
})
-- 防伤：用最不值钱的一张匹配装备防止伤害
jiancheng:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return jiancheng
