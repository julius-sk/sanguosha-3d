-- General: tj362__houzhaoning (侯昭宁)  Skill: tj362__herong (和戎)
-- adapted from tenyear/tenyear_huicui/skills/herong.lua
local herong = fk.CreateSkill {
  name = "tj362__herong",
}

Fk:loadTranslationTable{
  ["tj362__herong"] = "和戎",
  [":tj362__herong"] = "出牌阶段限一次，你可以展示一名其他角色的一张手牌，然后你选择一张手牌与之交换，若这两张牌：类型相同，防止你下次受到的伤害，你与其各从牌堆获得一张装备牌；类型不同，你弃置其两张牌，然后对其造成1点伤害。",

  ["#tj362__herong"] = "和戎：展示一名角色的一张手牌，然后选择一张手牌与其交换，根据类别是否相同执行效果",
  ["#tj362__herong-show"] = "和戎：请选择一张手牌与其交换",
  ["#tj362__herong-discard"] = "和戎：弃置 %dest 两张牌并对其造成1点伤害",
  ["@@tj362__herong"] = "和戎",

}

herong:addEffect("active", {
  anim_type = "control",
  prompt = "#tj362__herong",
  card_num = 0,
  target_num = 1,
  max_phase_use_time = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = herong.name,
    })
    local type = Fk:getCardById(card).type
    target:showCards(card)
    if player:isKongcheng() then return end
    local card2 = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = herong.name,
      prompt = "#tj362__herong-show",
      cancelable = false,
    })
    if not table.contains(target:getCardIds("h"), card) then return end
    local yes = type == Fk:getCardById(card2[1]).type
    room:swapCards(player, {
      { player, card2 },
      { target, { card } },
    }, herong.name)
    if yes then
      if not player.dead then
        room:setPlayerMark(player, "@@tj362__herong", 1)
        card = room:getCardsFromPileByRule(".|.|.|.|.|equip")
        if #card > 0 then
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, herong.name, nil, false, player)
        end
      end
      if not target.dead then
        card = room:getCardsFromPileByRule(".|.|.|.|.|equip")
        if #card > 0 then
          room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonJustMove, herong.name, nil, false, target)
        end
      end
    else
      if player.dead or target.dead then return end
      local cards = room:askToChooseCards(player, {
        min = 2,
        max = 2,
        target = target,
        flag = "he",
        skill_name = herong.name,
        prompt = "#tj362__herong-discard::"..target.id,
      })
      if #cards > 0 then
        room:throwCard(cards, herong.name, target, player)
        if target.dead then return end
      end
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = herong.name,
      }
    end
  end,
})

herong:addEffect(fk.DetermineDamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@@tj362__herong") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj362__herong", 0)
    data:preventDamage()
  end,
})

-- AI (batch3): target the enemy with most hand cards; swap away the cheapest hand card; discard equips first.
herong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and p:getHandcardNum() > n then best, n = p, p:getHandcardNum() end
    end
    if best then return { {}, { best } }, 50 end
    return nil
  end,
})
herong:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
herong:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ids = {}
    for _, area in ipairs({ "$Equip", "$Hand" }) do
      for _, pair in ipairs(ai.data.data or {}) do
        if pair[1] == area then table.insertTable(ids, pair[2]) end
      end
    end
    local max = (ai.data.extra_data or {}).max or 2
    return table.slice(ids, 1, max + 1), 1
  end,
})

return herong
