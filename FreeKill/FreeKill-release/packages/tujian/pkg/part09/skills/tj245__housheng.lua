-- General: 乐周妃 (tj245__lezhoufei) / Skill: 篌声
-- original
local housheng = fk.CreateSkill {
  name = "tj245__housheng",
}

Fk:loadTranslationTable{
  ["tj245__housheng"] = "篌声",
  [":tj245__housheng"] = "你的体力值变化后，你可弃置一张“箜篌”然后选择一项执行：1.摸X张牌并防止一名角色下次受到的伤害；2.令一名其他角色交给一名异性角色X张牌且其使用的下一张即时牌无效。(X为本回合此技能发动次数)",

  ["#tj245__housheng-invoke"] = "篌声：你可以弃置一张“箜篌”，然后选择一项执行",
  ["tj245__housheng_draw"] = "摸%arg张牌并防止一名角色下次受到的伤害",
  ["tj245__housheng_give"] = "令一名其他角色交给一名异性角色%arg张牌，且其使用的下一张即时牌无效",
  ["#tj245__housheng-prevent"] = "篌声：选择一名角色，防止其下次受到的伤害",
  ["#tj245__housheng-from"] = "篌声：选择一名其他角色，其须交给一名异性角色%arg张牌，且其使用的下一张即时牌无效",
  ["#tj245__housheng-to"] = "篌声：选择 %dest 交出牌的对象（须与其性别不同）",
  ["#tj245__housheng-cards"] = "篌声：请交给 %dest %arg张牌",
  ["@@tj245__housheng_prevent"] = "篌声 防伤",
  ["@@tj245__housheng_null"] = "篌声 牌无效",
}

local function konghouCards(player)
  return table.filter(player:getCardIds("h"), function(id)
    return Fk:getCardById(id):getMark("@@tj245__konghou-inhand") > 0 and not player:prohibitDiscard(id)
  end)
end

housheng:addEffect(fk.HpChanged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(housheng.name) and data.num ~= 0 and
      #konghouCards(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local ids = konghouCards(player)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      pattern = tostring(Exppattern{ id = ids }),
      skill_name = housheng.name,
      prompt = "#tj245__housheng-invoke",
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, housheng.name, player, player)
    if player.dead then return end
    local x = player:usedSkillTimes(housheng.name, Player.HistoryTurn)
    local all_choices = { "tj245__housheng_draw:::"..x, "tj245__housheng_give:::"..x }
    local choices = table.simpleClone(all_choices)
    -- option 2 needs another player that has a player of the opposite gender to give cards to
    local givers = table.filter(room:getOtherPlayers(player, false), function(p)
      return table.find(room:getOtherPlayers(p, false), function(q)
        return p:compareGenderWith(q, true)
      end) ~= nil
    end)
    if #givers == 0 then
      table.remove(choices, 2)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = housheng.name,
    })
    if choice:startsWith("tj245__housheng_draw") then
      player:drawCards(x, housheng.name)
      if player.dead then return end
      local tos = room:askToChoosePlayers(player, {
        targets = room.alive_players,
        min_num = 1,
        max_num = 1,
        prompt = "#tj245__housheng-prevent",
        skill_name = housheng.name,
        cancelable = false,
      })
      if #tos > 0 then
        room:setPlayerMark(tos[1], "@@tj245__housheng_prevent", 1)
      end
    else
      local tos = room:askToChoosePlayers(player, {
        targets = givers,
        min_num = 1,
        max_num = 1,
        prompt = "#tj245__housheng-from:::"..x,
        skill_name = housheng.name,
        cancelable = false,
      })
      if #tos == 0 then return end
      local from = tos[1]
      local receivers = table.filter(room:getOtherPlayers(from, false), function(q)
        return from:compareGenderWith(q, true)
      end)
      tos = room:askToChoosePlayers(player, {
        targets = receivers,
        min_num = 1,
        max_num = 1,
        prompt = "#tj245__housheng-to::"..from.id,
        skill_name = housheng.name,
        cancelable = false,
      })
      if #tos == 0 then return end
      local to = tos[1]
      local n = math.min(x, #from:getCardIds("he"))
      if n > 0 then
        local cards = room:askToCards(from, {
          min_num = n,
          max_num = n,
          include_equip = true,
          skill_name = housheng.name,
          prompt = "#tj245__housheng-cards::"..to.id..":"..n,
          cancelable = false,
        })
        if #cards > 0 then
          room:obtainCard(to, cards, false, fk.ReasonGive, from, housheng.name)
        end
      end
      if not from.dead then
        room:setPlayerMark(from, "@@tj245__housheng_null", 1)
      end
    end
  end,
})

housheng:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj245__housheng_prevent") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj245__housheng_prevent", 0)
    data:preventDamage()
  end,
})

-- the next instant card (basic card or common trick) used by the marked player has no effect
housheng:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj245__housheng_null") > 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj245__housheng_null", 0)
    data:setNullified() -- 整张牌无效，并发送“无效”日志
  end,
})

-- an enemy who can be made to give cards to a friend of mine of the other gender (giver, receiver), if any
local function houshengGive(ai)
  for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
    if ai:isEnemy(p) and not p:isNude() then
      for _, q in ipairs(ai.room:getOtherPlayers(p, false)) do
        if ai:isFriend(q) and p:compareGenderWith(q, true) then return p, q end
      end
    end
  end
end

-- AI: spend a 箜篌 (cheapest) when low on hp or holding 2+. Prefer making an enemy hand cards to a friend
-- (and nullify its next card) unless I'm at hp <= 2, then draw and shield myself.
housheng:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 or (#cards < 2 and ai.player.hp > 2) then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
housheng:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local want = (ai.player.hp > 2 and houshengGive(ai)) and "tj245__housheng_give" or "tj245__housheng_draw"
    for _, c in ipairs(choices) do
      if c:startsWith(want) then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})
housheng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets, prompt = ai:getEnabledTargets(), ai.data[2] or ""
    local pick
    if prompt:startsWith("#tj245__housheng-prevent") then
      for _, p in ipairs(targets) do
        if ai:isFriend(p) and (not pick or p.hp < pick.hp) then pick = p end
      end
    elseif prompt:startsWith("#tj245__housheng-from") then
      pick = houshengGive(ai)
      if not (pick and table.contains(targets, pick)) then
        pick = nil
        for _, p in ipairs(targets) do
          if ai:isEnemy(p) and (not pick or #p:getCardIds("he") > #pick:getCardIds("he")) then pick = p end
        end
      end
    else
      for _, p in ipairs(targets) do
        if ai:isFriend(p) and (not pick or p:getHandcardNum() < pick:getHandcardNum()) then pick = p end
      end
    end
    return { pick or targets[1] }, 1
  end,
})
-- AI (the giver): hand over the cheapest cards
housheng:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, ai.data[4].min_num + 1), 0
  end,
})

return housheng
