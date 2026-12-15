-- General: 刘协 (tj307__liuxie) / Skill: 帝佑
-- original
local diyou = fk.CreateSkill {
  name = "tj307__diyou",
}

Fk:loadTranslationTable{
  ["tj307__diyou"] = "帝佑",
  [":tj307__diyou"] = "当你成为其他角色的牌的目标时，你可以弃置两张牌（不足则全弃，无牌则不弃）再摸两张牌，然后你可以亮出牌堆顶一张牌，若判定牌类别与此牌不同则此牌对你无效。",
  ["#tj307__diyou-invoke"] = "帝佑：%src 对你使用%arg，你可以弃置两张牌再摸两张牌",
  ["#tj307__diyou-discard"] = "帝佑：请弃置两张牌（不足则全弃）",
  ["#tj307__diyou-show"] = "帝佑：是否亮出牌堆顶一张牌？若其类别与%arg不同，此牌对你无效",
}

diyou:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(diyou.name) and data.from and data.from ~= player and
      not data.cancelled
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = diyou.name,
      prompt = "#tj307__diyou-invoke:" .. data.from.id .. "::" .. data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getCardIds("he"), function(id)
      return not player:prohibitDiscard(id)
    end)
    if #cards > 0 then
      local n = math.min(2, #cards)
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = diyou.name,
        prompt = "#tj307__diyou-discard",
        cancelable = false,
      })
    end
    if player.dead then return end
    player:drawCards(2, diyou.name)
    if player.dead then return end
    if not room:askToSkillInvoke(player, {
      skill_name = diyou.name,
      prompt = "#tj307__diyou-show:::" .. data.card:toLogString(),
    }) then return end
    local ids = room:getNCards(1)
    if #ids == 0 then return end
    room:turnOverCardsFromDrawPile(player, ids, diyou.name)
    local shown = Fk:getCardById(ids[1])
    room:delay(600)
    if shown.type ~= data.card.type then
      data:setNullified(player)
    end
    room:cleanProcessingArea(ids, diyou.name)
  end,
})

-- AI (batch3): against cards from enemies (or when holding <= 1 card) cycle 2 cards and try to nullify.
diyou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local from = use and use.data.from
    if from and ai:isEnemy(from) then return true end
    return ai.data[2] ~= nil and ai.data[2]:startsWith("#tj307__diyou-invoke") and #ai.player:getCardIds("he") <= 1
  end,
})

return diyou
