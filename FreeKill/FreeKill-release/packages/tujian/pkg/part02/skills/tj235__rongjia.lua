-- General: 贺齐 (tj235__heqi) / Skill: 戎甲 (tj235__rongjia)
-- 非装备牌「置入装备区」照新月杀崔令仪「华裳」的做法（用户 2026-12-11 指示）：
-- 把牌作为一张空白装备（<栏位>__tj_blank，见 pkg/cards）的实体牌放进一个空装备栏。
-- 这样它真的在装备区里，可以被拆、被顺、被其他技能看到。没有空装备栏时不能置入。
-- 其余部分 original；置入装备区的写法参考 tenyear/pkg/tenyear_huicui/skills/huachang.lua (GPL-3.0)
local rongjia = fk.CreateSkill {
  name = "tj235__rongjia",
}

Fk:loadTranslationTable{
  ["tj235__rongjia"] = "戎甲",
  [":tj235__rongjia"] = "游戏开始时，将每种颜色各一张牌置入你的装备区，若你的装备区每存在一种颜色的牌时你计算与其他角色的距离-1。你使用一张牌结算后，可将一张相同花色的非装备手牌置入你的装备区。当你的手牌数少于X你将手牌数补至等同于X。当你成为【杀】的目标时，你可以弃置装备区中一种颜色的所有牌视为使用【闪】，然后你可以选择一名攻击范围内不包含你的其他角色，展示你与其至多2X张牌。弃置其中所有【闪】并对其造成等量伤害。（X为你装备区牌的花色数）",

  ["#tj235__rongjia-put"] = "戎甲：你可以将一张%arg非装备手牌置入一个空装备栏",
  ["#tj235__rongjia-jink"] = "戎甲：你可以弃置装备区一种颜色的所有牌，视为对此%arg使用【闪】",
  ["tj235__rongjia_red"] = "弃置所有红色牌",
  ["tj235__rongjia_black"] = "弃置所有黑色牌",
  ["#tj235__rongjia-choose"] = "戎甲：你可以选择一名攻击范围内不包含你的其他角色，展示你与其共计至多%arg张手牌，弃置其中的【闪】并对其造成等量伤害",
  ["#tj235__rongjia-show"] = "戎甲：展示你的至多%arg张手牌（其余名额用于展示 %dest 的手牌）",
  ["#tj235__rongjia-show2"] = "戎甲：展示 %dest 的至多%arg张手牌",
}

---@param player Player
---@return integer[]
local function equipCards(player)
  return table.simpleClone(player:getCardIds("e"))
end

local slot_names = {
  [Player.WeaponSlot] = "weapon",
  [Player.ArmorSlot] = "armor",
  [Player.OffensiveRideSlot] = "offensive_horse",
  [Player.DefensiveRideSlot] = "defensive_horse",
  [Player.TreasureSlot] = "treasure",
}

--- 空着的装备栏
---@param player ServerPlayer
local function emptySlots(player)
  return table.filter(player.equipSlots, function(slot)
    return slot_names[slot] ~= nil and player:hasEmptyEquipSlot(Util.convertSubtypeAndEquipSlot(slot))
  end)
end

--- 把一张牌作为空白装备置入指定（或随机一个）空装备栏
---@param player ServerPlayer
---@param id integer
---@param slot? string
local function putIntoEquip(player, id, slot)
  local room = player.room
  local slots = emptySlots(player)
  if #slots == 0 then return false end
  if not slot or not table.contains(slots, slot) then slot = table.random(slots) end
  local card = Fk:cloneCard(slot_names[slot] .. "__tj_blank")
  card:addSubcard(id)
  room:moveCardIntoEquip(player, card, rongjia.name, true, player)
  return true
end

---@param player Player
---@return integer
local function suitNum(player)
  local suits = {}
  for _, id in ipairs(equipCards(player)) do
    table.insertIfNeed(suits, Fk:getCardById(id).suit)
  end
  table.removeOne(suits, Card.NoSuit)
  return #suits
end

---@param player Player
---@return integer
local function colorNum(player)
  local colors = {}
  for _, id in ipairs(equipCards(player)) do
    table.insertIfNeed(colors, Fk:getCardById(id).color)
  end
  table.removeOne(colors, Card.NoColor)
  return #colors
end

rongjia:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(rongjia.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, color in ipairs({ Card.Red, Card.Black }) do
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).color == color
      end)
      if #cards > 0 then
        table.insert(ids, table.random(cards))
      end
    end
    for _, id in ipairs(ids) do
      if player.dead or not putIntoEquip(player, id) then break end
    end
  end,
})

rongjia:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(rongjia.name) then
      return -colorNum(from)
    end
  end,
})

rongjia:addEffect(fk.CardUseFinished, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(rongjia.name) and data.card.suit ~= Card.NoSuit and
      #emptySlots(player) > 0 and
      table.find(player:getCardIds("h"), function (id)
        local c = Fk:getCardById(id)
        return c.suit == data.card.suit and c.type ~= Card.TypeEquip
      end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      pattern = ".|.|"..data.card:getSuitString().."|.|.|^equip",
      skill_name = rongjia.name,
      prompt = "#tj235__rongjia-put:::"..data.card:getSuitString(true),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local slots = emptySlots(player)
    if #slots == 0 then return end
    local slot = slots[1]
    if #slots > 1 then
      slot = room:askToChoice(player, { choices = slots, skill_name = rongjia.name })
    end
    putIntoEquip(player, event:getCostData(self).cards[1], slot)
  end,
})

rongjia:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(rongjia.name) and player:getHandcardNum() < suitNum(player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = suitNum(player) - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, rongjia.name)
    end
  end,
})

rongjia:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(rongjia.name) and data.card.trueName == "slash" and
      colorNum(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    if table.find(equipCards(player), function (id) return Fk:getCardById(id).color == Card.Red end) then
      table.insert(choices, "tj235__rongjia_red")
    end
    if table.find(equipCards(player), function (id) return Fk:getCardById(id).color == Card.Black end) then
      table.insert(choices, "tj235__rongjia_black")
    end
    if #choices == 0 then return false end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "tj235__rongjia_red", "tj235__rongjia_black", "Cancel" },
      skill_name = rongjia.name,
      prompt = "#tj235__rongjia-jink:::"..data.card:toLogString(),
    })
    if choice == "tj235__rongjia_red" or choice == "tj235__rongjia_black" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local color = event:getCostData(self).choice == "tj235__rongjia_red" and Card.Red or Card.Black
    -- X is evaluated when the skill is invoked (before the cost is paid)
    local x = suitNum(player)
    local ids = table.filter(equipCards(player), function (id)
      return Fk:getCardById(id).color == color
    end)
    room:throwCard(ids, rongjia.name, player, player)
    if player.dead then return end
    -- the virtual jink is used when this slash asks for a response (see fk.AskForCardUse below)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj235__rongjia = data.extra_data.tj235__rongjia or {}
    table.insertIfNeed(data.extra_data.tj235__rongjia, player.id)

    if x == 0 then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:inMyAttackRange(player)
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj235__rongjia-choose:::"..(2 * x),
      skill_name = rongjia.name,
      cancelable = true,
    })
    if #tos == 0 then return end
    local to = tos[1]
    local mine = {}
    if not player:isKongcheng() then
      mine = room:askToCards(player, {
        min_num = 0,
        max_num = 2 * x,
        include_equip = false,
        skill_name = rongjia.name,
        prompt = "#tj235__rongjia-show::"..to.id..":"..(2 * x),
        cancelable = true,
      })
    end
    local theirs = {}
    local rest = math.min(2 * x - #mine, to:getHandcardNum())
    if rest > 0 and not to.dead then
      theirs = room:askToChooseCards(player, {
        target = to,
        min = 0,
        max = rest,
        flag = "h",
        skill_name = rongjia.name,
        prompt = "#tj235__rongjia-show2::"..to.id..":"..rest,
      })
    end
    if #mine > 0 then
      player:showCards(mine)
    end
    if #theirs > 0 and not to.dead then
      to:showCards(theirs)
    end
    local n = 0
    local my_jinks = table.filter(mine, function (id)
      return Fk:getCardById(id).trueName == "jink" and table.contains(player:getCardIds("h"), id)
    end)
    if #my_jinks > 0 and not player.dead then
      n = n + #my_jinks
      room:throwCard(my_jinks, rongjia.name, player, player)
    end
    local their_jinks = table.filter(theirs, function (id)
      return Fk:getCardById(id).trueName == "jink" and table.contains(to:getCardIds("h"), id)
    end)
    if #their_jinks > 0 and not to.dead then
      n = n + #their_jinks
      room:throwCard(their_jinks, rongjia.name, to, player)
    end
    if n > 0 and not to.dead then
      room:damage{
        from = player.dead and nil or player,
        to = to,
        damage = n,
        skillName = rongjia.name,
      }
    end
  end,
})

rongjia:addEffect(fk.AskForCardUse, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none") and
      not player:prohibitUse(Fk:cloneCard("jink")) then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect, true)
      if effect_event == nil then return false end
      local use_event = effect_event:findParent(GameEvent.UseCard, true)
      if use_event == nil then return false end
      local use = use_event.data
      return use.card.trueName == "slash" and use.extra_data and use.extra_data.tj235__rongjia and
        table.contains(use.extra_data.tj235__rongjia, player.id)
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if use_event then
      table.removeOne(use_event.data.extra_data.tj235__rongjia, player.id)
    end
    local card = Fk:cloneCard("jink")
    card.skillName = rongjia.name
    data.result = {
      from = player,
      card = card,
      tos = {},
    }
    return true
  end,
})

-- AI: put cheapest matching card; dodge enemy slashes with equips when short of 【闪】; strike back with shown 【闪】.
local function handJinks(player)
  return table.filter(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end)
end

rongjia:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data, prompt = ai.data[4] or {}, ai.data[2] or ""
    if data.skillName ~= rongjia.name then return nil end
    local cards = ai:getEnabledCards()
    if prompt:startsWith("#tj235__rongjia-show") then
      local jinks = table.filter(cards, function(id) return Fk:getCardById(id).trueName == "jink" end)
      return table.slice(jinks, 1, (data.num or #jinks) + 1), 1
    end
    cards = table.filter(cards, function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

rongjia:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    if table.contains(choices, "Cancel") then
      local use_event = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      local from = use_event and use_event.data.from
      if (from and ai:isFriend(from)) or (#handJinks(player) > 0 and player.hp > 2) then return { "Cancel" }, 0 end
      local best, best_n = nil, 99
      for _, c in ipairs(choices) do
        if c ~= "Cancel" then
          local color = c == "tj235__rongjia_red" and Card.Red or Card.Black
          local n = #table.filter(player:getCardIds("e"), function(id) return Fk:getCardById(id).color == color end)
          if n < best_n then best, best_n = c, n end
        end
      end
      return { best or "Cancel" }, 1
    end
    -- empty slot to fill: keep the weapon / armor slots free for real equipment
    for _, slot in ipairs({ Player.TreasureSlot, Player.OffensiveRideSlot, Player.DefensiveRideSlot, Player.ArmorSlot }) do
      if table.contains(choices, slot) then return { slot }, 1 end
    end
    return { choices[1] }, 1
  end,
})

rongjia:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_n = nil, -1
    local mine = #handJinks(ai.player)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and p:getHandcardNum() > best_n then best, best_n = p, p:getHandcardNum() end
    end
    if best and (mine > 0 or best_n > 1) then return { best }, 1 end
    return {}, 0
  end,
})

rongjia:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data or {}
    local res = {}
    for _, pile in ipairs(ai.data.data or {}) do
      for _, id in ipairs(pile[2]) do
        if #res < (ex.max or 1) then table.insert(res, id) end
      end
    end
    return res, 1
  end,
})

return rongjia
