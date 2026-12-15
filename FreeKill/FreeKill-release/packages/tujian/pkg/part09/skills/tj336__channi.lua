-- General: 严夫人 (tj336__yanfuren) / Skill: 谗逆
-- adapted from tenyear/pkg/tenyear_huicui/skills/channi.lua
local channi = fk.CreateSkill {
  name = "tj336__channi",
}

Fk:loadTranslationTable{
  ["tj336__channi"] = "谗逆",
  [":tj336__channi"] = "出牌阶段限一次，你可以选择一名其他角色并交给其至少一张手牌，然后其可以将至多等量的手牌当【决斗】使用：当其因此【决斗】而造成伤害后，其摸X张牌；当其因此【决斗】而受到伤害后，你弃置所有手牌（X为其转化此【决斗】的牌数）。",

  ["#tj336__channi"] = "谗逆：将任意张手牌交给一名角色，其可以将手牌当【决斗】使用",
  ["#tj336__channi-invoke"] = "谗逆：将至多%arg张手牌当【决斗】使用，若造成伤害你摸等量牌，若受到伤害则 %src 弃置所有手牌",

}

channi:addEffect("active", {
  anim_type = "support",
  prompt = "#tj336__channi",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(channi.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local n = #effect.cards
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, channi.name, nil, false, player)
    if target.dead or #target:getHandlyIds() == 0 then return end
    local use = room:askToUseVirtualCard(target, {
      name = "duel",
      skill_name = channi.name,
      prompt = "#tj336__channi-invoke:"..player.id.."::"..n,
      cancelable = true,
      card_filter = {
        n = { 1, n },
        cards = target:getHandlyIds(),
      },
      skip = true,
    })
    if use then
      use.extra_data = use.extra_data or {}
      use.extra_data.channi_data = { player.id, target.id, n }
      room:useCard(use)
    end
  end,
})

local spec = {
  can_trigger = function(self, event, target, player, data)
    if not player.dead and target and not target.dead and data.card and
      table.contains(data.card.skillNames, channi.name) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if not use_event then return false end
      local use = use_event.data
      if use.extra_data then
        local channi_data = use.extra_data.channi_data
        if channi_data and channi_data[1] == player.id and channi_data[2] == target.id then
          event:setCostData(self, {choice = #Card:getIdList(data.card)})
          return true
        end
      end
    end
  end,
}

channi:addEffect(fk.Damage, {
  mute = true,
  is_delay_effect = true,
  can_trigger = spec.can_trigger,
  on_use = function(self, event, target, player, data)
    target:drawCards(event:getCostData(self).choice, channi.name)
  end,
})

channi:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = spec.can_trigger,
  on_use = function(self, event, target, player, data)
    player:throwAllCards("h", channi.name)
  end,
})

-- AI (严夫人): hand my least valuable hand card to a teammate so they can 【决斗】 an enemy; never feed enemies.
-- AI (receiver, asked via virtual_viewas): turn 1 least valuable hand card into 【决斗】 at the best enemy, or skip.
channi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] == "virtual_viewas" then
        local cards = ai:getEnabledCards()
        if #cards == 0 then return nil end
        ai:sortCards(cards, "keep_value")
        local card = Fk:cloneCard("duel")
        card:addSubcard(cards[1])
        card.skillName = channi.name
        local best, best_v = nil, 0
        for _, p in ipairs(card:getAvailableTargets(ai.player, ai.data[4])) do
          if ai:isEnemy(p) then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = { p }, card = card }
            end)
            if v > best_v then best, best_v = p, v end
          end
        end
        if best then return { { cards[1] }, { best } }, best_v end
        return nil
      end
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not to or p.hp > to.hp) then to = p end
    end
    if not to then return nil end
    return { { cards[1] }, { to } }, 40
  end,
})

return channi
