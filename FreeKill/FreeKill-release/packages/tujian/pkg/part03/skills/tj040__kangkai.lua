-- General: tj040__moucaoang (谋曹昂)  Skill: 慷忾
-- adapted from sp/pkg/sp/skills/kangkai.lua

local kangkai = fk.CreateSkill {
  name = "tj040__kangkai",
}

Fk:loadTranslationTable{
  ["tj040__kangkai"] = "慷忾",
  [":tj040__kangkai"] = "当一名角色成为单目标伤害牌的目标后，若你与其距离1以内，你可以摸一张牌，然后展示你的一张牌并令其获得之。若此牌为仅可以指定自己的牌，该角色可以使用此牌。",

  ["#tj040__kangkai-self"] = "慷忾：你可以摸一张牌，然后展示你的一张牌",
  ["#tj040__kangkai-invoke"] = "慷忾：你可以摸一张牌，然后展示一张牌并令 %dest 获得之",
  ["#tj040__kangkai-give"] = "慷忾：展示一张牌并令 %dest 获得之，若为仅能指定自己的牌其可以使用",
  ["#tj040__kangkai-use"] = "慷忾：你可以使用%arg",
}

kangkai:addEffect(fk.TargetConfirmed, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(kangkai.name) and data.card.is_damage_card and data:isOnlyTarget(target) and
      (target == player or player:distanceTo(target) <= 1)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if target == player then
      return room:askToSkillInvoke(player, {
        skill_name = kangkai.name,
        prompt = "#tj040__kangkai-self",
      })
    elseif room:askToSkillInvoke(player, {
      skill_name = kangkai.name,
      prompt = "#tj040__kangkai-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, kangkai.name)
    if player:isNude() or player.dead or target.dead then return end
    local card = room:askToCards(player, {
      skill_name = kangkai.name,
      min_num = 1,
      max_num = 1,
      prompt = "#tj040__kangkai-give::" .. target.id,
      include_equip = true,
      cancelable = false,
    })[1]
    if not card then return end
    player:showCards(card)
    if player.dead or target.dead then return end
    if room:getCardOwner(card) ~= player then return end
    if target ~= player then
      room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonGive, kangkai.name, nil, true, player)
    end
    if not table.contains(target:getCardIds("h"), card) or target.dead then return end
    -- a card that can only target its user (equipment, peach, analeptic, ex_nihilo, lightning ...)
    local c = Fk:getCardById(card)
    local fixed = c:getFixedTargets(target)
    if not c.multiple_targets and fixed and #fixed == 1 and fixed[1] == target then
      room:askToUseRealCard(target, {
        pattern = { card },
        skill_name = kangkai.name,
        prompt = "#tj040__kangkai-use:::" .. c:toLogString(),
      })
    end
  end,
})

-- AI：自己或队友被指定时发动（敌人不帮）。
local function kangkaiTarget(ai)
  local id = tonumber((ai.data[2] or ""):split(":")[3] or "")
  return id and ai.room:getPlayerById(id) or ai.player
end
kangkai:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return ai:isFriend(kangkaiTarget(ai))
  end,
})
-- 给牌：队友优先给【闪】、【桃】，自己优先挑能马上装上的装备；其余给最不值钱的。
kangkai:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    local to, me = kangkaiTarget(ai), ai.player
    local hand = me:getCardIds("h")
    local pick
    if to == me then
      pick = table.find(cards, function(id)
        local c = Fk:getCardById(id)
        return table.contains(hand, id) and c.type == Card.TypeEquip and me:hasEmptyEquipSlot(c.sub_type)
      end)
    else
      for _, name in ipairs({ "jink", "peach" }) do
        pick = pick or table.find(cards, function(id) return Fk:getCardById(id).trueName == name end)
      end
    end
    if not pick then
      ai:sortCards(cards, "keep_value")
      pick = cards[1]
    end
    return { pick }, 1
  end,
})

return kangkai
