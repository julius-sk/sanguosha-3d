-- General: 谋曹性 (tj331__moucaoxing)
-- Skill: 流矢 (tj331__liushi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/liushi.lua

local liushi = fk.CreateSkill{
  name = "tj331__liushi",
}

Fk:loadTranslationTable{
  ["tj331__liushi"] = "流矢",
  [":tj331__liushi"] = "出牌阶段或当你受到伤害后，你可以将一张本轮未以此法利用过的花色的牌置于牌堆顶，视为对一名角色使用一张【杀】（不计入次数且无次数限制）。",

  ["#tj331__liushi"] = "流矢：将一张本轮未以此法用过的花色的牌置于牌堆顶，视为对一名角色使用【杀】",
  ["@tj331__liushi-round"] = "流矢",
}

local mark_name = "@tj331__liushi-round"

---@param player Player
---@param to Player
local function canSlash(player, to)
  local slash = Fk:cloneCard("slash")
  slash.skillName = liushi.name
  return to ~= player and player:canUseTo(slash, to, { bypass_times = true })
end

---@param room Room
---@param player ServerPlayer
---@param to ServerPlayer
---@param id integer
local function doLiushi(room, player, to, id)
  room:addTableMarkIfNeed(player, mark_name, Fk:getCardById(id):getSuitString(true))
  room:moveCards({
    ids = { id },
    from = player,
    toArea = Card.DrawPile,
    moveReason = fk.ReasonPut,
    skillName = liushi.name,
    moveVisible = true,
    proposer = player,
  })
  if player.dead or to.dead then return end
  room:useVirtualCard("slash", nil, player, to, liushi.name, true)
end

liushi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj331__liushi",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return not player:isNude()
  end,
  card_filter = function(self, player, to_select, selected)
    local card = Fk:getCardById(to_select)
    return #selected == 0 and card.suit ~= Card.NoSuit and
      not table.contains(player:getTableMark(mark_name), card:getSuitString(true))
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and #selected_cards == 1 and canSlash(player, to_select)
  end,
  on_use = function(self, room, effect)
    doLiushi(room, effect.from, effect.tos[1], effect.cards[1])
  end,
})

liushi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(liushi.name) and not player:isNude() and
      table.find(player:getCardIds("he"), function(id)
        local card = Fk:getCardById(id)
        return card.suit ~= Card.NoSuit and
          not table.contains(player:getTableMark(mark_name), card:getSuitString(true))
      end) and
      table.find(player.room.alive_players, function(p)
        return canSlash(player, p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local suits = table.filter({ "spade", "heart", "club", "diamond" }, function(s)
      return not table.contains(player:getTableMark(mark_name), "log_"..s)
    end)
    local targets = table.filter(room.alive_players, function(p)
      return canSlash(player, p)
    end)
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = targets,
      pattern = ".|.|"..table.concat(suits, ","),
      skill_name = liushi.name,
      prompt = "#tj331__liushi",
      cancelable = true,
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local dat = event:getCostData(self)
    doLiushi(player.room, player, dat.tos[1], dat.cards[1])
  end,
})

-- AI：用最不值钱的可用牌，对收益最高的敌人视为出杀（出牌阶段与受伤后共用一套决策）
local function liushiPlan(ai, ids, targets)
  if ai.mem.tj331_liushi ~= nil then return ai.mem.tj331_liushi end
  local plan, best = false, 0
  ai:sortCards(ids, "keep_value")
  local id = ids[1]
  if id then
    local slash = Fk:cloneCard("slash")
    slash.skillName = liushi.name
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = slash }
        end) - ai:getCardValue(id, "keep_value") / 2
        if v > best then plan, best = { p, id, v }, v end
      end
    end
  end
  ai.mem.tj331_liushi = plan
  return plan
end
liushi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return nil end
    ai:selectCard(cards[1], true)
    local plan = liushiPlan(ai, { cards[1] }, ai:getEnabledTargets())
    ai:selectCard(cards[1], false)
    if not plan then return nil end
    return { { plan[2] }, { plan[1] } }, plan[3]
  end,
})
liushi:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = liushiPlan(ai, ai:getEnabledCards(), table.map(ai.data[4].targets, function(id) return ai.room:getPlayerById(id) end))
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = liushiPlan(ai, ai:getEnabledCards(), table.map(ai.data[4].targets, function(id) return ai.room:getPlayerById(id) end))
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return liushi
