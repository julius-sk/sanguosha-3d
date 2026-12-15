-- General: tj060__qinghegongzhu (清河公主)  Skill: 谮构
-- adapted from tenyear/pkg/tenyear_huicui/skills/zengou.lua

local zengou = fk.CreateSkill {
  name = "tj060__zengou",
}

Fk:loadTranslationTable {
  ["tj060__zengou"] = "谮构",
  [":tj060__zengou"] = "出牌阶段限一次，你可以将至多体力上限张牌交给一名其他角色并摸等量张牌（交给其的牌标记为“谮构”牌），然后该角色下一次体力值增加或使用牌后，其展示所有手牌并失去X点体力（X为其手牌中的“谮构”牌数）且移除这些“谮构”牌的标记。",

  ["#tj060__zengou"] = "谮构：交给一名角色至多%arg张牌并摸等量牌，其下次体力增加或使用牌后失去体力",
  ["@@tj060__zengou"] = "谮构",
  ["@@tj060__zengou-inhand"] = "谮构",
}

zengou:addEffect("active", {
  anim_type = "control",
  prompt = function(self, player)
    return "#tj060__zengou:::" .. player.maxHp
  end,
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zengou.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < player.maxHp
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = effect.cards
    room:moveCardTo(cards, Card.PlayerHand, target, fk.ReasonGive, zengou.name, nil, false, player, "@@tj060__zengou-inhand")
    room:setPlayerMark(target, "@@tj060__zengou", player.id)
    if not player.dead then
      player:drawCards(#cards, zengou.name)
    end
  end,
})

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room --[[@as Room]]
    room:notifySkillInvoked(player, "tj060__zengou", "offensive")
    player:broadcastSkillInvoke("tj060__zengou")
    room:setPlayerMark(target, "@@tj060__zengou", 0)
    if target:isKongcheng() then return end
    local cards = target:getCardIds("h")
    local n = #table.filter(cards, function(id)
      return Fk:getCardById(id):getMark("@@tj060__zengou-inhand") > 0
    end)
    target:showCards(cards)
    if target.dead or n == 0 then return end
    room:loseHp(target, n, zengou.name)
    if target:isKongcheng() then return end
    for _, cid in ipairs(target:getCardIds("h")) do
      if Fk:getCardById(cid):getMark("@@tj060__zengou-inhand") > 0 then
        room:setCardMark(Fk:getCardById(cid), "@@tj060__zengou-inhand", 0)
      end
    end
  end,
}

zengou:addEffect(fk.HpRecover, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target:getMark("@@tj060__zengou") == player.id and player:hasSkill("tj060__zengou")
        and target:getHandcardNum() > 0 and
        not not table.find(target:getCardIds("h"), function(cid, index, array)
          return Fk:getCardById(cid):getMark("@@tj060__zengou-inhand") ~= 0
        end)
  end,
  on_use = spec.on_use,
})

zengou:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target:getMark("@@tj060__zengou") == player.id and player:hasSkill("tj060__zengou")
        and target:getHandcardNum() > 0 and
        not not table.find(target:getCardIds("h"), function(cid, index, array)
          return Fk:getCardById(cid):getMark("@@tj060__zengou-inhand") ~= 0
        end)
  end,
  on_use = spec.on_use,
})

zengou:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    for _, move in ipairs(data) do
      if (move.from and move.from == player) or (move.to and move.to == player) then
        return player:getMark("@@tj060__zengou") ~= 0 and ((player:getHandcardNum() > 0 and
          not table.find(player:getCardIds("h"), function(cid, index, array)
            return Fk:getCardById(cid):getMark("@@tj060__zengou-inhand") ~= 0
          end)) or player:isKongcheng())
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj060__zengou", 0)
  end
})

-- AI：把至多体力上限张不值钱的手牌（不给桃/酒/无懈）交给体力最低的敌人，自己摸回等量的牌。
zengou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not to or p.hp < to.hp) then to = p end
    end
    if not to then return end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return table.contains(player:getCardIds("h"), id) and
        not table.contains({ "peach", "analeptic", "nullification" }, Fk:getCardById(id).trueName)
    end)
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    cards = table.slice(cards, 1, player.maxHp + 1)
    return { cards, { to } }, 100 * #cards
  end,
})

return zengou
