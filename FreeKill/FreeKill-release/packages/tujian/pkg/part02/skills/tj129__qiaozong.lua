-- General: 谋简雍孙乾 (tj129__moujianyongsunqian) / Skill: 巧纵 (tj129__qiaozong)
-- original
local qiaozong = fk.CreateSkill {
  name = "tj129__qiaozong",
}

Fk:loadTranslationTable{
  ["tj129__qiaozong"] = "巧纵",
  [":tj129__qiaozong"] = "每个回合开始时，你可以将手牌调整至你当前体力，若你的手牌数因此：增加，你的拼点牌点数永久增加手牌变化数；不变，你回复一点体力，当前回合角色使用下一张即时牌不可被响应；减少，你获得当前回合角色区域内一张牌，其可以交给你一张牌然后获得一个阴阳鱼。",

  ["#tj129__qiaozong-invoke"] = "巧纵：你可以将手牌调整至%arg张",
  ["#tj129__qiaozong-discard"] = "巧纵：请弃置%arg张手牌",
  ["#tj129__qiaozong-give"] = "巧纵：你可以交给 %src 一张牌，然后获得一个“阴阳鱼”",
  ["@tj129__qiaozong_pindian"] = "巧纵 拼点+",
  ["@@tj129__qiaozong-turn"] = "巧纵 不可响应",
}

qiaozong:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qiaozong.name)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = qiaozong.name,
      prompt = "#tj129__qiaozong-invoke:::"..math.max(player.hp, 0),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local before = player:getHandcardNum()
    local n = math.max(player.hp, 0) - before
    if n > 0 then
      player:drawCards(n, qiaozong.name)
    elseif n < 0 then
      room:askToDiscard(player, {
        min_num = -n,
        max_num = -n,
        include_equip = false,
        skill_name = qiaozong.name,
        prompt = "#tj129__qiaozong-discard:::"..(-n),
        cancelable = false,
      })
    end
    if player.dead then return end
    local change = player:getHandcardNum() - before
    if change > 0 then
      room:addPlayerMark(player, "@tj129__qiaozong_pindian", change)
    elseif change == 0 then
      if player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = qiaozong.name,
        }
      end
      if not target.dead then
        room:setPlayerMark(target, "@@tj129__qiaozong-turn", 1)
      end
    else
      if target.dead or target == player or target:isAllNude() then return end
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "hej",
        skill_name = qiaozong.name,
      })
      room:obtainCard(player, id, false, fk.ReasonPrey, player, qiaozong.name)
      if player.dead or target.dead or target:isNude() then return end
      local cards = room:askToCards(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = qiaozong.name,
        prompt = "#tj129__qiaozong-give:"..player.id,
        cancelable = true,
      })
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, qiaozong.name, nil, false, target)
        if not target.dead then
          room:addPlayerMark(target, "@tj02__yinyangfish", 1)
          room:handleAddLoseSkills(target, "tj02__yinyangfish&", nil, false, true)
        end
      end
    end
  end,
})

-- the turn owner's next basic / non-delayed trick card cannot be responded to
qiaozong:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj129__qiaozong-turn") > 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj129__qiaozong-turn", 0)
    data.disresponsiveList = table.simpleClone(room.players)
  end,
})

-- your pindian card number is permanently increased
qiaozong:addEffect(fk.PindianCardsDisplayed, {
  can_refresh = function(self, event, target, player, data)
    return player:getMark("@tj129__qiaozong_pindian") > 0 and player:hasSkill(qiaozong.name) and
      (data.from == player or data.results[player] ~= nil)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:changePindianNumber(data, player, player:getMark("@tj129__qiaozong_pindian"), qiaozong.name)
  end,
})

-- AI: 手牌少于等于体力时发动（摸牌/回血）；要弃牌时只在弃 1 张且能拿敌方当前回合角色一张牌时发动
qiaozong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local cur = ai.room.current
    local n = math.max(player.hp, 0) - player:getHandcardNum()
    if n > 0 then return true end
    if n == 0 then
      return player:isWounded() or (cur ~= nil and ai:isFriend(cur))
    end
    return n == -1 and cur ~= nil and cur ~= player and ai:isEnemy(cur) and not cur:isAllNude()
  end,
})
-- 当前回合角色被拿牌后，可交给发动者一张牌换“阴阳鱼”：只给队友
qiaozong:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local to = tonumber(parts[2]) and ai.room:getPlayerById(tonumber(parts[2]))
    if not (to and ai:isFriend(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return qiaozong
