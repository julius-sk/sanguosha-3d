-- General: tj209__xingzhugejin (星诸葛瑾)  Skill: tj209__hongya (弘雅)
-- adapted from tenyear/tenyear_star/skills/hongya.lua
local hongya = fk.CreateSkill {
  name = "tj209__hongya",
}

Fk:loadTranslationTable{
  ["tj209__hongya"] = "弘雅",
  [":tj209__hongya"] = "每回合限两次，当你成为其他角色使用牌的目标时，你可以重铸一张比其使用的牌点数更大的手牌并令此牌对你无效；若你本次重铸的牌点数为你此前手牌中点数最大的牌，则你额外摸X张牌(X为你重铸牌后手牌中缺少的花色数)。",

  ["#tj209__hongya-ask"] = "弘雅：你可以重铸一张点数大于%arg的手牌，令此%arg2对你无效，若为手牌中点数最大的牌则额外摸牌",

}

hongya:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hongya.name) and
      data.from ~= player and not player:isKongcheng() and
      player:usedSkillTimes(hongya.name, Player.HistoryTurn) < 2 and
      data.card.number < 13 and data.card.number > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = hongya.name,
      pattern = ".|"..(data.card.number + 1).."~13",
      prompt = "#tj209__hongya-ask:::"..data.card.number..":"..data.card:toLogString(),
      cancelable = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = event:getCostData(self).cards or {}
    local yes = table.every(player:getCardIds("h"), function (id)
      return Fk:getCardById(card[1]).number >= Fk:getCardById(id).number
    end)
    room:recastCard(card, player, hongya.name)
    data:setNullified(player)
    if data.card.sub_type == Card.SubtypeDelayedTrick then
      data:cancelTarget(player)
    end
    if yes and not player.dead then
      local suits = { 1, 2, 3, 4 }
      for _, id in ipairs(player:getCardIds("h")) do
        table.removeOne(suits, Fk:getCardById(id).suit)
      end
      if #suits > 0 then
        player:drawCards(#suits, hongya.name)
      end
    end
  end,
})

-- AI: recasting costs nothing, so block every harmful card (and enemy delayed tricks). Recast the hand's top-number
-- card for the bonus draw unless it is a peach/wine, else the cheapest allowed card.
hongya:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local cards = ai:getEnabledCards()
    if not e or #cards == 0 then return {}, 0 end
    local use, player = e.data, ai.player
    local harm = ai:getBenefitOfEvents(function(logic)
      logic:useCard { from = use.from, tos = { player }, card = use.card }
    end)
    if not (harm < 0 or (ai:isEnemy(use.from) and use.card.sub_type == Card.SubtypeDelayedTrick)) then
      return {}, 0
    end
    local top = 0
    for _, id in ipairs(player:getCardIds("h")) do top = math.max(top, Fk:getCardById(id).number) end
    for _, id in ipairs(cards) do
      local c = Fk:getCardById(id)
      if c.number >= top and c.trueName ~= "peach" and c.trueName ~= "analeptic" then return { id }, 1 end
    end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return hongya
