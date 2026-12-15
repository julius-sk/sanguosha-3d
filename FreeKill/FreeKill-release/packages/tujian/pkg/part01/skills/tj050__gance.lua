-- General: tj050__mouguanqiujian (谋毌丘俭)  Skill: tj050__gance (干策)
-- original
local gance = fk.CreateSkill {
  name = "tj050__gance",
}

Fk:loadTranslationTable{
  ["tj050__gance"] = "干策",
  [":tj050__gance"] = "出牌阶段每种牌名限一次，你可以展示若干张颜色相同的牌并将其置于牌堆顶，视为连续使用任意次其中包含的一张即时牌（不得大于展示牌数），若两者相同，此技能本回合失效然后你从牌堆底摸本回合此技能发动次数张牌。",

  ["#tj050__gance"] = "干策：展示任意张颜色相同的牌并置于牌堆顶，视为连续使用其中一张即时牌至多等量次",
  ["#tj050__gance-use"] = "干策：视为使用其中一张即时牌（第%arg次，至多%arg2次）",
  ["#tj050__gance-again"] = "干策：你可以再视为使用【%arg】（第%arg2次）",
}

local function isInstant(card)
  return card.type == Card.TypeBasic or card:isCommonTrick()
end

gance:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj050__gance",
  min_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return not player:isNude()
  end,
  card_filter = function(self, player, to_select, selected)
    local card = Fk:getCardById(to_select)
    if card.color == Card.NoColor then return false end
    return #selected == 0 or card.color == Fk:getCardById(selected[1]).color
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected_cards == 0 then return false end
    -- at least one shown instant card whose name was not used by this skill in this phase
    local used = player:getTableMark("tj050__gance_names-phase")
    return table.find(selected_cards, function(id)
      local card = Fk:getCardById(id)
      return isInstant(card) and not table.contains(used, card.trueName)
    end) ~= nil
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = effect.cards
    local n = #cards
    local used = player:getTableMark("tj050__gance_names-phase")
    local names = {}
    for _, id in ipairs(cards) do
      local card = Fk:getCardById(id)
      if isInstant(card) and not table.contains(used, card.trueName) then
        table.insertIfNeed(names, card.name)
      end
    end
    player:showCards(cards)
    cards = table.filter(cards, function(id)
      return room:getCardOwner(id) == player
    end)
    if #cards > 0 then
      room:moveCards{
        ids = cards,
        from = player,
        toArea = Card.DrawPile,
        moveReason = fk.ReasonPut,
        skillName = gance.name,
        proposer = player,
        moveVisible = true,
      }
    end
    if player.dead or #names == 0 then return end

    local count = 0
    local use = room:askToUseVirtualCard(player, {
      name = names,
      skill_name = gance.name,
      prompt = "#tj050__gance-use:::1:"..n,
      cancelable = true,
    })
    if use then
      count = 1
      local name = use.card.name
      room:addTableMarkIfNeed(player, "tj050__gance_names-phase", use.card.trueName)
      while count < n and not player.dead do
        local again = room:askToUseVirtualCard(player, {
          name = name,
          skill_name = gance.name,
          prompt = "#tj050__gance-again:::"..name..":"..(count + 1),
          cancelable = true,
        })
        if not again then break end
        count = count + 1
      end
    end
    if count == n and not player.dead then
      room:invalidateSkill(player, gance.name, "-turn")
      local x = player:usedSkillTimes(gance.name, Player.HistoryTurn)
      if x > 0 then
        player:drawCards(x, gance.name, "bottom")
      end
    end
  end,
})

-- AI：挑手里一张「本阶段没用过牌名」的好即时牌作主牌（有可杀敌人的【杀】、决斗、无中生有、受伤时的桃、
-- 敌人有牌时的过河拆桥/顺手牵羊、火攻），再配上同色的装备/延时锦囊/已用过牌名的牌（保证可选牌名只有一个），
-- 连续视为使用主牌（杀只用一次：受次数限制）。后续视为使用（virtual_viewas）挑收益最高的目标，收益不为正就停。
local good = { slash = 150, duel = 120, ex_nihilo = 110, peach = 150, dismantlement = 80, snatch = 90, fire_attack = 50 }
gance:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 4,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "virtual_viewas" then
      -- 首次询问传的是牌名表（namebox），要先在弹窗里选定牌名（AI 只会让候选牌名只有一个）
      local ex = ai.data[4] or {}
      local name = ex.choices and ex.choices[1]
      if ex.namebox and name then
        ai.handler:update("Interaction", "1", "update", { elemType = "ExpandItem", name = name, cid = 1 })
      end
      local card = ai:getSelectedCard()
      if not card then return nil end
      local best, best_val = nil, 0
      for targets in self:searchTargetSelections(ai) do
        local tos = targets
        if #tos == 0 and (card.trueName == "peach" or card.trueName == "ex_nihilo") then tos = { ai.player } end
        if #tos > 0 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = tos, card = card }
          end)
          if v > best_val then best, best_val = { {}, targets, ex.namebox and name or nil }, v end
        end
      end
      return best, best_val
    elseif ai.command == "AskForUseActiveSkill" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local used = player:getTableMark("tj050__gance_names-phase")
    local hand = player:getCardIds("h")
    local enemies = table.filter(ai.room:getOtherPlayers(player, false), function(p) return ai:isEnemy(p) end)
    -- 一次视为使用的收益：对自己用的牌模拟对自己，其余取对最佳敌人的模拟收益
    local function sim(c)
      local clone = Fk:cloneCard(c.name)
      if c.trueName == "peach" or c.trueName == "ex_nihilo" then
        return ai:getBenefitOfEvents(function(logic) logic:useCard { from = player, tos = { player }, card = clone } end)
      end
      local v
      for _, p in ipairs(enemies) do
        if player:canUseTo(clone, p) then
          local x = ai:getBenefitOfEvents(function(logic) logic:useCard { from = player, tos = { p }, card = clone } end)
          if v == nil or x > v then v = x end
        end
      end
      return v
    end
    local best, best_val, best_cap
    for _, id in ipairs(hand) do
      local c = Fk:getCardById(id)
      if good[c.trueName] and c.color ~= Card.NoColor and not table.contains(used, c.trueName) and player:canUse(c) then
        local cap = 3
        if c.trueName == "peach" then
          cap = player:getLostHp()
        end
        local v = cap > 0 and sim(c) or nil
        if v and v > 0 and (best_val == nil or v > best_val) then best, best_val, best_cap = id, v, cap end
      end
    end
    if not best then return nil end
    local key = Fk:getCardById(best)
    local pick = { best }
    for _, id in ipairs(hand) do
      local c = Fk:getCardById(id)
      if #pick < best_cap and id ~= best and c.color == key.color and
        (c.type == Card.TypeEquip or c.sub_type == Card.SubtypeDelayedTrick or table.contains(used, c.trueName)) then
        table.insert(pick, id)
      end
    end
    -- 每多展示一张就多用一次；最后从牌堆底摸牌，算 40
    return { pick, {} }, best_val * #pick + 40
  end,
})

return gance
