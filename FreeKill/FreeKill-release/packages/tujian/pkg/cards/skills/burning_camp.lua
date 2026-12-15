-- 绽火燎营：对一名有牌的角色使用。你展示其一张牌，然后可以弃置一张与之花色相同的手牌；
-- 若如此做，你弃置被展示的牌并对其造成 1 点火焰伤害；若其受到此伤害时已横置，此牌结算结束后你获得之。
local skill = fk.CreateSkill {
  name = "burning_camp_skill",
}

Fk:loadTranslationTable{
  ["#burning_camp-discard"] = "绽火燎营：你可以弃置一张%arg手牌，弃置 %dest 被展示的牌并对其造成1点火焰伤害",
}

skill:addEffect("cardskill", {
  prompt = "#burning_camp_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    return not to_select:isNude() and
      (to_select ~= player or #table.filter(player:getCardIds("he"), function(id)
        return not table.contains(Card:getIdList(card), id) end) > 0)
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if from.dead or to.dead or to:isNude() then return end
    local id = room:askToChooseCard(from, {
      target = to,
      flag = "he",
      skill_name = skill.name,
    })
    to:showCards({ id })
    local shown = Fk:getCardById(id)
    if from.dead or shown.suit == Card.NoSuit then return end
    local cards = room:askToDiscard(from, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = skill.name,
      pattern = ".|.|" .. shown:getSuitString(),
      prompt = "#burning_camp-discard::" .. to.id .. ":" .. shown:getSuitString(true),
      cancelable = true,
    })
    if #cards == 0 then return end
    if table.contains(to:getCardIds("he"), id) then
      room:throwCard(id, skill.name, to, from)
    end
    if to.dead then return end
    local chained = to.chained
    room:damage({
      from = from,
      to = to,
      card = effect.card,
      damage = 1,
      damageType = fk.FireDamage,
      skillName = skill.name,
    })
    if chained then
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event then
        use_event.data.extra_data = use_event.data.extra_data or {}
        use_event.data.extra_data.burning_camp_back = true
      end
    end
  end,
})

skill:addEffect(fk.CardUseFinished, {
  global = true,
  mute = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and not player.dead and data.card.name == "burning_camp" and
      data.extra_data and data.extra_data.burning_camp_back and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, skill.name)
  end,
})

return skill
