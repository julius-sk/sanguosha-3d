-- General: 界法正 (tj124__jiefazheng) / Skill: 恩怨
-- 原创实现（恩的「获得两张以上令其摸牌」、怨的「受伤令来源选择」参考官方恩怨的结构）。判断：
--   * 「从摸牌阶段外获得的牌」：你在自己摸牌阶段之外获得的手牌，打上标记，用掉之前一直有效；
--   * 受到伤害每 1 点各询问一次；来源已死亡或就是你自己时不发动。
local enyuan = fk.CreateSkill {
  name = "tj124__enyuan",
}

Fk:loadTranslationTable{
  ["tj124__enyuan"] = "恩怨",
  [":tj124__enyuan"] = "当你一次性获得一名其他角色的至少两张牌后，你可以令其摸一张牌；你使用从摸牌阶段外获得的牌无次数限制且无法被响应。当你受到1点伤害后，你可以令伤害来源选择一项：1.随机交给你一张手牌，然后若此牌的花色不为♥️，你摸一张牌；2.失去1点体力并随机弃置一张牌。",

  ["#tj124__enyuan-draw"] = "恩怨：是否令 %dest 摸一张牌？",
  ["#tj124__enyuan-dmg"] = "恩怨：是否令 %dest 选择交给你一张手牌或失去1点体力？",
  ["tj124__enyuan_give"] = "随机交给 %src 一张手牌",
  ["tj124__enyuan_lose"] = "失去1点体力并随机弃置一张牌",
  ["@@tj124__enyuan-inhand"] = "恩怨",
}

local MARK = "@@tj124__enyuan-inhand"

-- 恩：一次获得一名其他角色至少两张牌
enyuan:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(enyuan.name) then return false end
    local count = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and move.from and move.from ~= player and
        not move.from.dead then
        count[move.from] = (count[move.from] or 0) + #move.moveInfo
      end
    end
    local tos = {}
    for p, n in pairs(count) do if n >= 2 then table.insert(tos, p) end end
    if #tos > 0 then
      player.room:sortByAction(tos)
      event:setCostData(self, { list = tos })
      return true
    end
  end,
  on_trigger = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).list) do
      if not player:hasSkill(enyuan.name) then break end
      if not p.dead then
        event:setCostData(self, { tos = { p } })
        self:doCost(event, target, player, data)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    return player.room:askToSkillInvoke(player, { skill_name = enyuan.name, prompt = "#tj124__enyuan-draw::" .. to.id })
  end,
  on_use = function(self, event, target, player, data)
    event:getCostData(self).tos[1]:drawCards(1, enyuan.name)
  end,
})

-- 摸牌阶段外获得的牌打标记
enyuan:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not player:hasSkill(enyuan.name, true) then return false end
    if player.phase == Player.Draw and player.room.current == player then return false end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then return true end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            room:setCardMark(Fk:getCardById(info.cardId), MARK, 1)
          end
        end
      end
    end
  end,
})

local function marked(card)
  if card:isVirtual() then
    local subs = card.subcards
    return #subs > 0 and table.every(subs, function(id) return Fk:getCardById(id):getMark(MARK) ~= 0 end)
  end
  return card:getMark(MARK) ~= 0
end

enyuan:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:hasSkill(enyuan.name) and marked(card)
  end,
})

enyuan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(enyuan.name) and marked(data.card)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
    data.extra_data = data.extra_data or {}
    data.extra_data.tj124__enyuan = true
  end,
})

enyuan:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.tj124__enyuan
  end,
  on_refresh = function(self, event, target, player, data)
    data.disresponsiveList = table.simpleClone(player.room.players)
  end,
})

-- 怨：每受到 1 点伤害
enyuan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(enyuan.name) and data.from and data.from ~= player and
      not data.from.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, { skill_name = enyuan.name, prompt = "#tj124__enyuan-dmg::" .. data.from.id }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    local choices = { "tj124__enyuan_lose" }
    if not from:isKongcheng() then table.insert(choices, 1, "tj124__enyuan_give:" .. player.id) end
    local choice = room:askToChoice(from, { choices = choices, skill_name = enyuan.name })
    if choice == "tj124__enyuan_lose" then
      room:loseHp(from, 1, enyuan.name)
      if not from.dead then
        local ids = table.filter(from:getCardIds("he"), function(id) return not from:prohibitDiscard(id) end)
        if #ids > 0 then room:throwCard(table.random(ids), enyuan.name, from, from) end
      end
    else
      local id = table.random(from:getCardIds("h"))
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonGive, enyuan.name, nil, false, from)
      if Fk:getCardById(id).suit ~= Card.Heart and not player.dead then
        player:drawCards(1, enyuan.name)
      end
    end
  end,
})

-- AI：恩——只令友方摸牌；怨——只对非友方来源发动。来源的二选一用引擎默认（第一项＝随机交一张手牌，比掉血划算）。
enyuan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    if not to then return false end
    if prompt:startsWith("#tj124__enyuan-draw") then return ai:isFriend(to) end
    return not ai:isFriend(to)
  end,
})

return enyuan
