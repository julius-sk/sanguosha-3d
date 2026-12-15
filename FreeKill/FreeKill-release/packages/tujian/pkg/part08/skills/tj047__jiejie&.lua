-- General: 辛宪英 (tj047__xinxianying) / Skill: 诫节 (tj047__jiejie) 的分发技能
-- 图鉴原创
local jiejie_active = fk.CreateSkill {
  name = "tj047__jiejie&",
}

Fk:loadTranslationTable{
  ["tj047__jiejie&"] = "诫节",
  [":tj047__jiejie&"] = "出牌阶段限一次，你可以令辛宪英观看你的手牌，然后其可以选择一种花色：你的手牌包含此花色，你本回合使用此花色的牌无次数限制，然后弃置其余花色的手牌；不含此花色，你从牌堆或弃牌堆中获得此花色的一张牌。",

  ["#tj047__jiejie&"] = "诫节：令辛宪英观看你的手牌，其可以选择一种花色",
  ["#tj047__jiejie-suit"] = "诫节：你可以为 %dest 选择一种花色（有则该花色无次数限制并弃置其余花色；没有则获得一张）",
  ["@tj047__jiejie-turn"] = "诫节",
  ["#tj047__jiejie-qingshi"] = "诫节：视为对 %dest 发动“清识”",
}

local function limit(owner)
  return owner:getMark("tj047__minjian_twice-turn") > 0 and 2 or 1
end

-- 「清识」的效果（与 tj047__qingshi.lua 一致）：阵营相同各摸一张，不同则弃置双方各一张牌
local function qingshi(room, player, to)
  if player.dead or to.dead then return end
  room:addTableMarkIfNeed(player, "tj047__qingshi", to)
  if player:isFriend(to) then
    player:drawCards(1, "tj047__qingshi")
    if not to.dead then to:drawCards(1, "tj047__qingshi") end
  else
    room:askToDiscard(player, { min_num = 1, max_num = 1, include_equip = true, skill_name = "tj047__qingshi", cancelable = false })
    if not to.dead and not to:isNude() and not player.dead then
      if to == player then
        room:askToDiscard(player, { min_num = 1, max_num = 1, include_equip = true, skill_name = "tj047__qingshi", cancelable = false })
      else
        local id = room:askToChooseCard(player, { target = to, flag = "he", skill_name = "tj047__qingshi" })
        room:throwCard(id, "tj047__qingshi", to, player)
      end
    end
  end
end

jiejie_active:addEffect("active", {
  anim_type = "support",
  prompt = "#tj047__jiejie&",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p:hasSkill("tj047__jiejie") and
        #table.filter(player:getTableMark("tj047__jiejie_used-phase"), function(id) return id == p.id end) < limit(p)
    end) ~= nil
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:hasSkill("tj047__jiejie") and
      #table.filter(player:getTableMark("tj047__jiejie_used-phase"), function(id) return id == to_select.id end) < limit(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local owner = effect.tos[1]
    room:addTableMark(player, "tj047__jiejie_used-phase", owner.id)
    local hand = player:getCardIds("h")
    if owner ~= player and #hand > 0 then
      room:viewCards(owner, { cards = hand, skill_name = "tj047__jiejie", prompt = "$ViewCardsFrom:" .. player.id })
    end
    -- 记录本轮以此法展示的花色数
    local suits = {}
    for _, id in ipairs(hand) do
      local s = Fk:getCardById(id).suit
      if s ~= Card.NoSuit then table.insertIfNeed(suits, s) end
    end
    local record = owner:getTableMark("tj047__jiejie_suits-round")
    record[tostring(player.id)] = math.max(record[tostring(player.id)] or 0, #suits)
    room:setPlayerMark(owner, "tj047__jiejie_suits-round", record)

    local choice = room:askToChoice(owner, {
      choices = { "log_spade", "log_heart", "log_club", "log_diamond", "Cancel" },
      skill_name = "tj047__jiejie",
      prompt = "#tj047__jiejie-suit::" .. player.id,
    })
    if choice ~= "Cancel" and not player.dead then
      local has = table.filter(player:getCardIds("h"), function(id) return Fk:getCardById(id):getSuitString(true) == choice end)
      if #has > 0 then
        room:addTableMarkIfNeed(player, "@tj047__jiejie-turn", choice)
        local rest = table.filter(player:getCardIds("h"), function(id)
          return Fk:getCardById(id):getSuitString(true) ~= choice and not player:prohibitDiscard(id)
        end)
        if #rest > 0 then room:throwCard(rest, "tj047__jiejie", player, player) end
      else
        local ids = room:getCardsFromPileByRule(".|.|" .. string.sub(choice, 5), 1, "allPiles")
        if #ids > 0 then room:obtainCard(player, ids, true, fk.ReasonJustMove, player, "tj047__jiejie") end
      end
    end
    -- 其本轮展示的花色数为唯一最多（没展示过的角色按 0 算）
    local mine = record[tostring(player.id)] or 0
    local unique = mine > 0
    for id, n in pairs(record) do
      if id ~= tostring(player.id) and n >= mine then unique = false end
    end
    if unique and not owner.dead and not player.dead and owner:hasSkill("tj047__qingshi") then
      room:sendLog{ type = "#tj047__jiejie-qingshi", from = owner.id, to = { player.id } }
      qingshi(room, owner, player)
    end
  end,
})

-- AI：辛宪英是队友（含自己）时发动
jiejie_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 7,
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    for _, t in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(t) then return { {}, { t } }, 30 end
    end
    return nil
  end,
})

return jiejie_active
