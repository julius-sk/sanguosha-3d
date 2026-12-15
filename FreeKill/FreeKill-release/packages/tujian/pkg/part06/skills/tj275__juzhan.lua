-- General: tj275__weiyanliangwenchou (威颜良&文丑)  Skill: tj275__juzhan (举战)
-- adapted from tenyear/tenyear_mou/skills/juzhanc.lua
local juzhanc = fk.CreateSkill {
  name = "tj275__juzhan",
}

Fk:loadTranslationTable{
  ["tj275__juzhan"] = "举战",
  [":tj275__juzhan"] = "①每回合限一次，你使用【杀】或普通锦囊牌指定目标后，若你手牌数大于等于体力值，你可以弃置一张手牌并令此牌额外结算一次； ②其他角色对你使用的【杀】或普通锦囊牌结算完成后，若你的手牌数小于等于体力值，你可以将一张手牌当此【杀】或普通锦囊牌对其使用。",

  ["#tj275__juzhan-invoke"] = "举战：你可以弃置一张手牌，令此%arg额外结算一次",
  ["#tj275__juzhan-use"] = "举战：你可以将一张手牌当【%arg】对 %dest 使用",

}

juzhanc:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juzhanc.name) and
      data.firstTarget and (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      player:getHandcardNum() >= player.hp and
      player:usedSkillTimes(juzhanc.name, Player.HistoryTurn) == 0 and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = juzhanc.name,
      cancelable = true,
      prompt = "#tj275__juzhan-invoke:::" .. data.card:toLogString(),
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:throwCard(event:getCostData(self).cards, juzhanc.name, player, player)
    data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
  end,
})

juzhanc:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(juzhanc.name) and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and table.contains(data.tos, player) and
      player:getHandcardNum() <= player.hp and
      player:usedSkillTimes(juzhanc.name, Player.HistoryTurn) == 0 and #player:getHandlyIds() > 0 and
      not target.dead and player:canUseTo(data.card, target, { bypass_distances = true, bypass_times = true })
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = data.card.name,
      skill_name = juzhanc.name,
      prompt = "#tj275__juzhan-use::"..target.id..":"..data.card.name,
      cancelable = true,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
        exclusive_targets = { target.id },
      },
      card_filter = {
        n = 1,
        cards = player:getHandlyIds(),
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

-- AI ①: discard the cheapest hand card when one more resolution of the card is worth more than that card
juzhanc:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local cards = ai:getEnabledCards()
    if not e or #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    local use = e.data
    local v = ai:getBenefitOfEvents(function(logic)
      logic:useCard { from = ai.player, tos = use.tos, card = use.card }
    end) - ai:getCardValue(cards[1], "keep_value") / 5
    if v <= 20 then return {}, 0 end
    return { cards[1] }, v
  end,
})
-- AI ②: askToUseVirtualCard reaches this ActiveStrategy first (current skill); the discard prompt is handed on
juzhanc:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    ai:selectCard(id, true)
    local card = ai:getSelectedCard()
    local ret, val = nil, 20
    if card then
      -- full legal target lists only (借刀 needs its second target too)
      for targets in self:searchTargetSelections(ai) do
        if #targets > 0 and ai:isEnemy(targets[1]) and card.skill:getMinTargetNum(ai.player) < 2 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = targets, card = card }
          end) - ai:getCardValue(id, "keep_value") / 5
          if v > val then ret, val = { { id }, targets }, v end
        end
      end
      ai:unSelectAllTargets()
    end
    ai:selectCard(id, false)
    return ret, val
  end,
})

return juzhanc
