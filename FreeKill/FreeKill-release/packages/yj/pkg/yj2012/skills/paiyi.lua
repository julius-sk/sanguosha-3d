local paiyi = fk.CreateSkill{
  name = "paiyi",
}

Fk:loadTranslationTable{
  ["paiyi"] = "排异",
  [":paiyi"] = "出牌阶段限一次，你可以将一张“权”置入弃牌堆，令一名角色摸两张牌，然后若该角色的手牌数大于你的手牌数，你对其造成1点伤害。",

  ["#paiyi"] = "排异：移去一张“权”，令一名角色摸两张牌，然后若其手牌数大于你，对其造成1点伤害",

  ["$paiyi1"] = "妨碍我的人，都得死！",
  ["$paiyi2"] = "此地容不下你！",
}

paiyi:addEffect("active", {
  anim_type = "control",
  prompt = "#paiyi",
  card_num = 1,
  target_num = 1,
  expand_pile = "zhonghui_quan",
  can_use = function(self, player)
    return #player:getPile("zhonghui_quan") > 0 and player:usedSkillTimes(paiyi.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getPile("zhonghui_quan"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
  local player = effect.from
  local target = effect.tos[1]
  room:moveCardTo(effect.cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, paiyi.name, nil, true, player)
  if target.dead then return end
  target:drawCards(2, paiyi.name)
  if target.dead then return end
  if target:getHandcardNum() > player:getHandcardNum() then
    room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = paiyi.name,
      }
    end
  end,
})

paiyi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cards = ai:getEnabledCards()
    local targets = ai:getEnabledTargets()
    if #cards < 1 or #targets == 0 then return {}, -1000 end
    ai:sortCards(cards, "use_value")
    local ret, benefit = nil, 0

    for _, p in ipairs(targets) do
      local tmp = ai:getBenefitOfEvents(function(logic)
        logic:moveCardTo(cards[1], Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile)
        logic:drawCards(p, 2)
        if p ~= player and p:getHandcardNum() + 2 > player:getHandcardNum() then
          logic:damage({
            from = player,
            to = p,
            damage = 1,
          })
        end
      end)
      if tmp > benefit then
        ret, benefit = p, tmp
      end
    end
    if ret then
      return { { cards[1] }, { ret } }, benefit
    end
  end,
})

return paiyi
