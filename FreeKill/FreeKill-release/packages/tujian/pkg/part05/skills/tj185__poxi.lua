-- General: 界甘宁 (tj185__jieganning) / Skill: 破袭
-- 出牌阶段部分 adapted from shzl/pkg/god/skills/poxi.lua (GPL-3.0)，效果档位改为本卡牌面；准备阶段部分原创。
-- 判断：
--   * 两张：护甲+1，并从牌堆随机获得一张装备牌；
--   * 三张：其跳过下一个摸牌阶段；其下一个出牌阶段里，每种类型（基本 / 锦囊 / 装备）的牌各只能使用一张；
--   * 四张：由你选择废除其一个装备栏。
local poxi = fk.CreateSkill {
  name = "tj185__poxi",
}

Fk:loadTranslationTable{
  ["tj185__poxi"] = "破袭",
  [":tj185__poxi"] = "准备阶段，你可以弃置一名其他角色区域里的一张牌。出牌阶段开始时，你可以观看一名其他角色的手牌，然後你可以弃置你与其手里共计四张不同花色的牌。若如此做，根据你弃置你手里的牌数执行如下效果：没有，你减一点体力上限；一张，你不能使用杀直到回合结束；二张，你获得一点护甲和一张装备牌；三张，你令其跳过下次摸牌阶段，其下个出牌阶段每种类型的牌只能使用一张；四张，你废除其一个装备栏并摸四张牌。",

  ["#tj185__poxi-start"] = "破袭：你可以弃置一名其他角色区域里的一张牌",
  ["#tj185__poxi-play"] = "破袭：你可以观看一名其他角色的手牌，并弃置你与其手里共计四张不同花色的牌",
  ["#tj185__poxi-ask"] = "破袭：弃置双方手里四张不同花色的牌",
  ["#tj185__poxi-abort"] = "破袭：废除 %dest 的一个装备栏",
  ["@@tj185__poxi_noslash-turn"] = "破袭禁杀",
  ["@@tj185__poxi_skipdraw"] = "破袭跳摸",
  ["@@tj185__poxi_limit"] = "破袭限牌",
}

Fk:addPoxiMethod{
  name = "tj185__poxi",
  prompt = "#tj185__poxi-ask",
  card_filter = function(to_select, selected, data)
    local suit = Fk:getCardById(to_select).suit
    if suit == Card.NoSuit then return false end
    return not table.find(selected, function(id) return Fk:getCardById(id).suit == suit end)
      and not (Self:prohibitDiscard(Fk:getCardById(to_select)) and table.contains(data[1][2], to_select))
  end,
  feasible = function(selected)
    return #selected == 4
  end,
}

poxi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(poxi.name) then return false end
    if player.phase == Player.Start then
      return table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isAllNude() end)
    elseif player.phase == Player.Play then
      return table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local start = player.phase == Player.Start
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return start and not p:isAllNude() or (not start and not p:isKongcheng())
      end),
      min_num = 1,
      max_num = 1,
      skill_name = poxi.name,
      prompt = start and "#tj185__poxi-start" or "#tj185__poxi-play",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if player.phase == Player.Start then
      local id = room:askToChooseCard(player, { target = to, flag = "hej", skill_name = poxi.name })
      room:throwCard(id, poxi.name, to, player)
      return
    end
    local mine, theirs = player:getCardIds("h"), to:getCardIds("h")
    local cards = room:askToPoxi(player, {
      poxi_type = poxi.name,
      data = { { player.general, mine }, { to.general, theirs } },
      cancelable = true,
    })
    if #cards == 0 then return end
    local c1 = table.filter(cards, function(id) return table.contains(mine, id) end)
    local c2 = table.filter(cards, function(id) return table.contains(theirs, id) end)
    local moves = {}
    if #c1 > 0 then
      table.insert(moves, { from = player, ids = c1, toArea = Card.DiscardPile, moveReason = fk.ReasonDiscard,
        proposer = player, skillName = poxi.name })
    end
    if #c2 > 0 then
      table.insert(moves, { from = to, ids = c2, toArea = Card.DiscardPile, moveReason = fk.ReasonDiscard,
        proposer = player, skillName = poxi.name })
    end
    room:moveCards(table.unpack(moves))
    if player.dead then return end
    local n = #c1
    if n == 0 then
      room:changeMaxHp(player, -1)
    elseif n == 1 then
      room:setPlayerMark(player, "@@tj185__poxi_noslash-turn", 1)
    elseif n == 2 then
      room:changeShield(player, 1)
      local eq = room:getCardsFromPileByRule(".|.|.|.|.|equip", 1)
      if #eq > 0 then room:obtainCard(player, eq, false, fk.ReasonJustMove, player, poxi.name) end
    elseif n == 3 then
      if not to.dead then
        room:setPlayerMark(to, "@@tj185__poxi_skipdraw", 1)
        room:setPlayerMark(to, "@@tj185__poxi_limit", 1)
      end
    elseif n == 4 then
      if not to.dead and #to:getAvailableEquipSlots() > 0 then
        local slot = room:askToChoice(player, {
          choices = to:getAvailableEquipSlots(),
          skill_name = poxi.name,
          prompt = "#tj185__poxi-abort::" .. to.id,
        })
        room:abortPlayerArea(to, slot)
      end
      if not player.dead then player:drawCards(4, poxi.name) end
    end
  end,
})

poxi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card and card.trueName == "slash" and player:getMark("@@tj185__poxi_noslash-turn") > 0 then return true end
    if card and player:getMark("@@tj185__poxi_limit") > 0 and player.phase == Player.Play then
      return table.contains(player:getTableMark("tj185__poxi_types-phase"), card.type)
    end
  end,
})

-- 跳过下一个摸牌阶段
poxi:addEffect(fk.EventPhaseChanging, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.phase == Player.Draw and player:getMark("@@tj185__poxi_skipdraw") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj185__poxi_skipdraw", 0)
    data.skipped = true
  end,
})

-- 下一个出牌阶段：每种类型的牌只能使用一张
poxi:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj185__poxi_limit") > 0 and player.phase == Player.Play
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "tj185__poxi_types-phase", data.card.type)
  end,
})
poxi:addEffect(fk.EventPhaseEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:getMark("@@tj185__poxi_limit") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj185__poxi_limit", 0)
  end,
})

-- AI. Plan for the play-phase discard: pick which suits come from my hand. Preference by my-card count:
-- 2 (armor + equip) > 3 (target skips draw) > 4 (abort slot, draw 4) > 1 (only if I hold no slash); never 0.
local SUITS = { Card.Spade, Card.Heart, Card.Club, Card.Diamond }
local function poxiPlan(ai, mine, theirs)
  local function bySuit(ids, sorted)
    local t = {}
    ids = table.simpleClone(ids)
    if sorted then ai:sortCards(ids, "keep_value") end
    for _, id in ipairs(ids) do
      local s = Fk:getCardById(id).suit
      if t[s] == nil and not (sorted and ai.player:prohibitDiscard(Fk:getCardById(id))) then t[s] = id end
    end
    return t
  end
  local m, o = bySuit(mine, true), bySuit(theirs, false)
  local hasSlash = table.find(mine, function(id) return Fk:getCardById(id).trueName == "slash" end)
  local order = hasSlash and { 2, 3, 4 } or { 2, 3, 4, 1 }
  for _, want in ipairs(order) do
    for mask = 0, 15 do
      local pick, n, ok = {}, 0, true
      for i, s in ipairs(SUITS) do
        local fromMe = (mask >> (i - 1)) & 1 == 1
        local id = fromMe and m[s] or (not fromMe and o[s])
        if not id then ok = false break end
        if fromMe then n = n + 1 end
        table.insert(pick, id)
      end
      if ok and n == want then return pick end
    end
  end
end

poxi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local start = (ai.data[2] or ""):startsWith("#tj185__poxi-start")
    local best, val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v
        if start then
          v = #p:getCardIds("he")
        elseif poxiPlan(ai, ai.player:getCardIds("h"), p:getCardIds("h")) then
          v = p:getHandcardNum()
        end
        if v and v > val then best, val = p, v end
      end
    end
    return best and { best } or {}, 1
  end,
})

poxi:addAI(Fk.Ltk.AI.newPoxiStrategy {
  think = function(self, ai)
    local d = ai.data.data
    return poxiPlan(ai, d[1][2], d[2][2]) or {}, 1
  end,
})

poxi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3]))
    if to then
      for _, sub in ipairs({ Card.SubtypeArmor, Card.SubtypeWeapon, Card.SubtypeDefensiveRide, Card.SubtypeTreasure, Card.SubtypeOffensiveRide }) do
        local slot = Util.convertSubtypeAndEquipSlot(sub)
        if table.contains(choices, slot) and #to:getEquipments(sub) > 0 then return { slot }, 1 end
      end
    end
    return { choices[1] }, 1
  end,
})

return poxi
