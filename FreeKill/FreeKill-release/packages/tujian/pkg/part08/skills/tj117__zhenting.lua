-- General: 蒋琬 (tj117__jiangwan)
-- Skill: 镇庭 (tj117__zhenting)
-- adapted from tenyear/pkg/tenyear_star/skills/zhenting.lua

local zhenting = fk.CreateSkill {
  name = "tj117__zhenting",
}

Fk:loadTranslationTable{
  ["tj117__zhenting"] = "镇庭",
  [":tj117__zhenting"] = "每回合结束时，若本回合至少两名角色受到过伤害，你可以重铸至多受过伤的角色数量的牌然后选择一项：1.令本回合受到过伤害的一名角色回复1点体力并摸一张牌；2.令本回合造成过伤害的一名角色获得本回合弃牌堆中两张牌。",

  ["#tj117__zhenting-recast"] = "镇庭：你可以重铸至多%arg张牌，然后选择一项",
  ["#tj117__zhenting-invoke"] = "镇庭：令受到过伤害的角色回复体力并摸一张牌，或令造成过伤害的角色获得两张牌",
  ["tj117__zhenting_active"] = "镇庭",
  ["tj117__zhenting_recover"] = "回复体力并摸牌",
  ["tj117__zhenting_card"] = "获得弃牌堆两张牌",
  ["#tj117__zhenting-prey"] = "镇庭：获得两张本回合进入弃牌堆的牌",
}

zhenting:addAuxActiveSkill("tj117__zhenting_active", {
  card_num = 0,
  target_num = 1,
  interaction = UI.ComboBox { choices = { "tj117__zhenting_recover", "tj117__zhenting_card" } },
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      -- candidate ids are stored in marks while the request is pending
      if self.interaction.data == "tj117__zhenting_recover" then
        return table.contains(player:getTableMark("tj117__zhenting_tos"), to_select.id)
      else
        return table.contains(player:getTableMark("tj117__zhenting_froms"), to_select.id)
      end
    end
  end,
})

---@param room Room
---@return integer[] @ cards that entered the discard pile this turn and are still there
local function discardedThisTurn(room)
  local cards = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
  end, Player.HistoryTurn)
  return cards
end

---@param room Room
---@return ServerPlayer[], ServerPlayer[] @ damage sources, damaged roles (both including dead ones)
local function damageRoles(room)
  local froms, tos = {}, {}
  room.logic:getActualDamageEvents(1, function (e)
    table.insertIfNeed(tos, e.data.to)
    if e.data.from then
      table.insertIfNeed(froms, e.data.from)
    end
  end, Player.HistoryTurn)
  return froms, tos
end

zhenting:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(zhenting.name) and not player:isNude() then
      local _, tos = damageRoles(player.room)
      return #tos > 1
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local _, tos = damageRoles(room)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = #tos,
      include_equip = true,
      skill_name = zhenting.name,
      prompt = "#tj117__zhenting-recast:::"..#tos,
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:recastCard(event:getCostData(self).cards, player, zhenting.name)
    if player.dead then return end
    local froms, tos = damageRoles(room)
    froms = table.filter(froms, function(p) return not p.dead end)
    tos = table.filter(tos, function(p) return not p.dead end)
    if #discardedThisTurn(room) == 0 then
      froms = {}
    end
    if #froms == 0 and #tos == 0 then return end
    room:setPlayerMark(player, "tj117__zhenting_froms", table.map(froms, Util.IdMapper))
    room:setPlayerMark(player, "tj117__zhenting_tos", table.map(tos, Util.IdMapper))
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj117__zhenting_active",
      prompt = "#tj117__zhenting-invoke",
      cancelable = false,
    })
    room:setPlayerMark(player, "tj117__zhenting_froms", 0)
    room:setPlayerMark(player, "tj117__zhenting_tos", 0)
    local to, choice
    if success and dat and #dat.targets > 0 then
      to, choice = dat.targets[1], dat.interaction
    elseif #tos > 0 then
      to, choice = tos[1], "tj117__zhenting_recover"
    else
      to, choice = froms[1], "tj117__zhenting_card"
    end
    if choice == "tj117__zhenting_recover" then
      if to:isWounded() then
        room:recover{
          who = to,
          num = 1,
          recoverBy = player,
          skillName = zhenting.name,
        }
      end
      if not to.dead then
        to:drawCards(1, zhenting.name)
      end
    else
      local cards = discardedThisTurn(room)
      if #cards == 0 then return end
      if #cards > 2 then
        local chosen = room:askToChooseCards(to, {
          target = to,
          min = 2,
          max = 2,
          flag = { card_data = {{ "pile_discard", cards }} },
          skill_name = zhenting.name,
          prompt = "#tj117__zhenting-prey",
        })
        if type(chosen) == "table" and #chosen == 2 then
          cards = chosen
        else
          cards = table.random(cards, 2)
        end
      end
      room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonJustMove, zhenting.name, nil, true, to)
    end
  end,
})

local keep_names = { "peach", "jink", "nullification", "analeptic" }

-- 选友方：优先让受伤的友方回血摸牌（体力低者优先），其次让造成过伤害的友方拿牌
local function zhentingPick(ai, froms, tos)
  local best, best_hp
  for _, p in ipairs(tos) do
    if ai:isFriend(p) and not p.dead and (not best or p.hp < best_hp) then best, best_hp = p, p.hp end
  end
  if best then return best, "tj117__zhenting_recover" end
  for _, p in ipairs(froms) do
    if ai:isFriend(p) and not p.dead then return p, "tj117__zhenting_card" end
  end
end

-- 重铸：只有能惠及友方时才发动；重铸手里的闲牌（不动桃闪无懈酒），没有闲牌就重铸一张最不值钱的
zhenting:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local froms, tos = damageRoles(ai.room)
    if #discardedThisTurn(ai.room) == 0 then froms = {} end
    if not zhentingPick(ai, froms, tos) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local junk = table.filter(cards, function(id)
      return table.contains(ai.player:getCardIds("h"), id) and
        not table.contains(keep_names, Fk:getCardById(id).trueName)
    end)
    if #junk == 0 then junk = { cards[1] } end
    return table.slice(junk, 1, data.num + 1), 1
  end,
})
-- 面板（tj117__zhenting_active）：按上面选友方；重铸询问转交给 choose_cards_skill
zhenting:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "tj117__zhenting_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local froms = table.map(player:getTableMark("tj117__zhenting_froms"), Util.Id2PlayerMapper)
    local tos = table.map(player:getTableMark("tj117__zhenting_tos"), Util.Id2PlayerMapper)
    local to, choice = zhentingPick(ai, froms, tos)
    if not to then
      -- 被迫选：给一个敌人摸一张牌的代价最小
      to, choice = tos[1] or froms[1], tos[1] and "tj117__zhenting_recover" or "tj117__zhenting_card"
      for _, p in ipairs(tos) do
        if not p:isWounded() then to = p break end
      end
    end
    if not to then return nil end
    ai.handler:update("Interaction", "1", "update", choice)
    return { {}, { to }, choice }, 1
  end,
})

return zhenting
